<script setup lang="ts">
import { messagesApi } from '@/api/messages';
import { roomsApi } from '@/api/rooms';
import echo from '@/echo';
import { useAuthStore } from '@/stores/auth';
import type { Message, Room, User } from '@/types';
import { computed, nextTick, onMounted, onUnmounted, ref } from 'vue';
import { useRoute, useRouter } from 'vue-router';

const route = useRoute();
const router = useRouter();
const auth = useAuthStore();

const roomId = Number(route.params.id);
const room = ref<Room | null>(null);
const messages = ref<Message[]>([]);
const onlineUsers = ref<User[]>([]);
const typingUsers = ref<Record<number, string>>({});
const content = ref('');
const sending = ref(false);
const loading = ref(true);
const messagesEnd = ref<HTMLElement | null>(null);

// eslint-disable-next-line @typescript-eslint/no-explicit-any
let presenceChannel: any = null;
const typingTimers: Record<number, ReturnType<typeof setTimeout>> = {};
let lastWhisperAt = 0;

const typingLabel = computed(() => {
    const names = Object.values(typingUsers.value);
    if (names.length === 0) return '';
    if (names.length === 1) return `${names[0]} is typing…`;
    if (names.length === 2) return `${names[0]} and ${names[1]} are typing…`;
    return 'Several people are typing…';
});

onMounted(async () => {
    try {
        const [roomRes, msgRes] = await Promise.all([
            roomsApi.list(),
            messagesApi.getByRoom(roomId),
        ]);
        room.value = roomRes.data.find((r) => r.id === roomId) ?? null;
        if (!room.value) {
            router.push({ name: 'rooms' });
            return;
        }
        messages.value = msgRes.data;
        await scrollToBottom();
    } finally {
        loading.value = false;
    }

    presenceChannel = echo.join(`chat.${roomId}`)
        .here((users: User[]) => {
            onlineUsers.value = users;
        })
        .joining((user: User) => {
            if (!onlineUsers.value.find((u) => u.id === user.id)) {
                onlineUsers.value.push(user);
            }
        })
        .leaving((user: User) => {
            onlineUsers.value = onlineUsers.value.filter((u) => u.id !== user.id);
            clearTimeout(typingTimers[user.id]);
            delete typingUsers.value[user.id];
        })
        .listen('.message.sent', (data: Message) => {
            if (data.user?.id === auth.user?.id) return;
            if (!messages.value.find((m) => m.id === data.id)) {
                messages.value.push(data);
                scrollToBottom();
            }
        })
        .listenForWhisper('typing', (data: { id: number; name: string }) => {
            if (data.id === auth.user?.id) return;
            typingUsers.value[data.id] = data.name;
            clearTimeout(typingTimers[data.id]);
            typingTimers[data.id] = setTimeout(() => {
                delete typingUsers.value[data.id];
            }, 3000);
        });
});

onUnmounted(() => {
    echo.leave(`chat.${roomId}`);
});

async function sendMessage() {
    const text = content.value.trim();
    if (!text || sending.value) return;

    content.value = '';
    sending.value = true;

    // Optimistic update
    const tempId = Date.now();
    const optimistic: Message = {
        id: tempId,
        room_id: roomId,
        user_id: auth.user!.id,
        content: text,
        user: auth.user!,
        created_at: new Date().toISOString(),
        updated_at: new Date().toISOString(),
    };
    messages.value.push(optimistic);
    await scrollToBottom();

    try {
        const { data } = await messagesApi.send({ room_id: roomId, content: text });
        // Replace optimistic with real message
        const idx = messages.value.findIndex((m) => m.id === tempId);
        if (idx !== -1) messages.value[idx] = data;
    } catch {
        messages.value = messages.value.filter((m) => m.id !== tempId);
    } finally {
        sending.value = false;
    }
}

function onTyping() {
    const now = Date.now();
    if (now - lastWhisperAt < 1000) return;
    lastWhisperAt = now;
    presenceChannel?.whisper('typing', { id: auth.user?.id, name: auth.user?.name });
}

async function scrollToBottom() {
    await nextTick();
    messagesEnd.value?.scrollIntoView({ behavior: 'smooth' });
}

function formatTime(dateStr: string) {
    return new Date(dateStr).toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' });
}

function isOwn(msg: Message) {
    return msg.user_id === auth.user?.id;
}
</script>

<template>
    <div class="flex h-screen flex-col bg-gray-950 text-white">
        <!-- Header -->
        <header class="flex items-center gap-4 border-b border-gray-800 bg-gray-900 px-6 py-4">
            <button
                @click="router.push({ name: 'rooms' })"
                class="rounded-lg p-1.5 text-gray-400 transition hover:bg-gray-800 hover:text-white"
            >
                ← Back
            </button>
            <div class="flex-1">
                <h1 class="font-bold"># {{ room?.name ?? '…' }}</h1>
                <p v-if="room?.description" class="text-xs text-gray-400">{{ room.description }}</p>
            </div>

            <!-- Online users -->
            <div v-if="onlineUsers.length > 0" class="flex items-center gap-2">
                <span class="flex items-center gap-1 text-xs text-gray-400">
                    <span class="h-2 w-2 rounded-full bg-green-500"></span>
                    {{ onlineUsers.length }} online
                </span>
                <div class="flex -space-x-2">
                    <div
                        v-for="u in onlineUsers.slice(0, 5)"
                        :key="u.id"
                        :title="u.name"
                        class="flex h-7 w-7 items-center justify-center rounded-full border-2 border-gray-900 bg-indigo-600 text-xs font-bold uppercase"
                    >
                        {{ u.name.charAt(0) }}
                    </div>
                    <div
                        v-if="onlineUsers.length > 5"
                        class="flex h-7 w-7 items-center justify-center rounded-full border-2 border-gray-900 bg-gray-700 text-xs font-bold text-gray-300"
                    >
                        +{{ onlineUsers.length - 5 }}
                    </div>
                </div>
            </div>
        </header>

        <!-- Messages -->
        <div class="flex-1 overflow-y-auto px-4 py-6">
            <div v-if="loading" class="flex h-full items-center justify-center text-gray-500">
                Loading messages…
            </div>

            <div v-else-if="messages.length === 0" class="flex h-full items-center justify-center text-gray-500">
                No messages yet. Say hello! 👋
            </div>

            <div v-else class="mx-auto max-w-3xl space-y-4">
                <div
                    v-for="msg in messages"
                    :key="msg.id"
                    :class="['flex gap-3', isOwn(msg) ? 'flex-row-reverse' : '']"
                >
                    <!-- Avatar -->
                    <div
                        class="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-indigo-600 text-xs font-bold uppercase"
                    >
                        {{ msg.user?.name?.charAt(0) ?? '?' }}
                    </div>

                    <!-- Bubble -->
                    <div :class="['max-w-[70%]', isOwn(msg) ? 'items-end' : 'items-start', 'flex flex-col gap-1']">
                        <span class="text-xs text-gray-500">
                            {{ isOwn(msg) ? 'You' : msg.user?.name }}
                            · {{ formatTime(msg.created_at) }}
                        </span>
                        <div
                            :class="[
                                'rounded-2xl px-4 py-2.5 text-sm leading-relaxed',
                                isOwn(msg)
                                    ? 'rounded-tr-sm bg-indigo-600 text-white'
                                    : 'rounded-tl-sm bg-gray-800 text-gray-100',
                            ]"
                        >
                            {{ msg.content }}
                        </div>
                    </div>
                </div>

                <div ref="messagesEnd" />
            </div>
        </div>

        <!-- Input -->
        <div class="border-t border-gray-800 bg-gray-900 px-4 pt-2 pb-4">
            <!-- Typing indicator -->
            <div class="mx-auto max-w-3xl">
                <div
                    v-if="typingLabel"
                    class="flex items-center gap-2 px-1 pb-2 text-xs text-gray-400"
                >
                    <span class="flex gap-0.5">
                        <span class="animate-bounce [animation-delay:-0.3s]">·</span>
                        <span class="animate-bounce [animation-delay:-0.15s]">·</span>
                        <span class="animate-bounce">·</span>
                    </span>
                    <span>{{ typingLabel }}</span>
                </div>
            </div>
            <form @submit.prevent="sendMessage" class="mx-auto flex max-w-3xl gap-3">
                <input
                    v-model="content"
                    type="text"
                    placeholder="Type a message…"
                    :disabled="sending"
                    class="flex-1 rounded-xl border border-gray-700 bg-gray-800 px-4 py-2.5 text-white placeholder-gray-500 outline-none transition focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20 disabled:opacity-50"
                    @keydown.enter.exact.prevent="sendMessage"
                    @input="onTyping"
                />
                <button
                    type="submit"
                    :disabled="sending || !content.trim()"
                    class="rounded-xl bg-indigo-600 px-5 py-2.5 font-semibold text-white transition hover:bg-indigo-500 disabled:opacity-50"
                >
                    Send
                </button>
            </form>
        </div>
    </div>
</template>
