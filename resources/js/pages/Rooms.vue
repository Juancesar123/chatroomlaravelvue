<script setup lang="ts">
import { roomsApi } from '@/api/rooms';
import { useAuthStore } from '@/stores/auth';
import type { Room } from '@/types';
import { onMounted, ref } from 'vue';
import { useRouter } from 'vue-router';

const router = useRouter();
const auth = useAuthStore();

const rooms = ref<Room[]>([]);
const loading = ref(true);
const showModal = ref(false);
const roomName = ref('');
const roomDescription = ref('');
const creating = ref(false);
const error = ref('');

onMounted(async () => {
    await loadRooms();
});

async function loadRooms() {
    loading.value = true;
    try {
        const { data } = await roomsApi.list();
        rooms.value = data;
    } finally {
        loading.value = false;
    }
}

async function createRoom() {
    if (!roomName.value.trim()) return;
    creating.value = true;
    error.value = '';
    try {
        const { data } = await roomsApi.create({
            name: roomName.value,
            description: roomDescription.value || undefined,
        });
        rooms.value.unshift(data);
        showModal.value = false;
        roomName.value = '';
        roomDescription.value = '';
    } catch (e: unknown) {
        const err = e as { response?: { data?: { message?: string; errors?: Record<string, string[]> } } };
        const msgs = err.response?.data?.errors;
        error.value = msgs ? Object.values(msgs).flat().join(' ') : 'Failed to create room';
    } finally {
        creating.value = false;
    }
}

async function handleLogout() {
    await auth.logout();
    router.push({ name: 'login' });
}

function formatDate(dateStr: string) {
    return new Date(dateStr).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
}
</script>

<template>
    <div class="min-h-screen bg-gray-950 text-white">
        <!-- Navbar -->
        <header class="border-b border-gray-800 bg-gray-900 px-6 py-4">
            <div class="mx-auto flex max-w-5xl items-center justify-between">
                <div class="flex items-center gap-2">
                    <span class="text-2xl">💬</span>
                    <span class="text-xl font-bold">ChatRoom</span>
                </div>
                <div class="flex items-center gap-4">
                    <span class="text-sm text-gray-400">{{ auth.user?.name }}</span>
                    <button
                        @click="handleLogout"
                        class="rounded-lg border border-gray-700 px-4 py-1.5 text-sm text-gray-300 transition hover:border-gray-500 hover:text-white"
                    >
                        Logout
                    </button>
                </div>
            </div>
        </header>

        <main class="mx-auto max-w-5xl px-6 py-10">
            <div class="mb-8 flex items-center justify-between">
                <div>
                    <h2 class="text-2xl font-bold">Rooms</h2>
                    <p class="mt-1 text-sm text-gray-400">Join a conversation or create a new room</p>
                </div>
                <button
                    @click="showModal = true"
                    class="rounded-lg bg-indigo-600 px-5 py-2.5 font-semibold text-white transition hover:bg-indigo-500"
                >
                    + New Room
                </button>
            </div>

            <div v-if="loading" class="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
                <div
                    v-for="i in 6"
                    :key="i"
                    class="h-28 animate-pulse rounded-xl bg-gray-800"
                />
            </div>

            <div v-else-if="rooms.length === 0" class="py-20 text-center text-gray-500">
                No rooms yet. Create the first one!
            </div>

            <div v-else class="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
                <router-link
                    v-for="room in rooms"
                    :key="room.id"
                    :to="`/rooms/${room.id}`"
                    class="group rounded-xl border border-gray-800 bg-gray-900 p-5 transition hover:border-indigo-600 hover:bg-gray-800"
                >
                    <div class="mb-3 flex items-start justify-between">
                        <div class="flex h-10 w-10 items-center justify-center rounded-lg bg-indigo-600/20 text-xl">
                            #
                        </div>
                        <span class="text-xs text-gray-500">{{ formatDate(room.created_at) }}</span>
                    </div>
                    <h3 class="font-semibold text-white group-hover:text-indigo-300">{{ room.name }}</h3>
                    <p class="mt-1 truncate text-sm text-gray-400">{{ room.description || 'No description' }}</p>
                    <p class="mt-2 text-xs text-gray-500">by {{ room.creator?.name ?? 'Unknown' }}</p>
                </router-link>
            </div>
        </main>

        <!-- Create Room Modal -->
        <Transition name="fade">
            <div
                v-if="showModal"
                class="fixed inset-0 z-50 flex items-center justify-center bg-black/60 p-4"
                @click.self="showModal = false"
            >
                <div class="w-full max-w-md rounded-2xl bg-gray-900 p-8 shadow-2xl">
                    <h3 class="mb-6 text-xl font-bold">Create a new room</h3>

                    <form @submit.prevent="createRoom" class="space-y-4">
                        <div>
                            <label class="mb-1.5 block text-sm font-medium text-gray-300">Room name</label>
                            <input
                                v-model="roomName"
                                type="text"
                                required
                                placeholder="e.g. General"
                                class="w-full rounded-lg border border-gray-700 bg-gray-800 px-4 py-2.5 text-white placeholder-gray-500 outline-none focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
                            />
                        </div>
                        <div>
                            <label class="mb-1.5 block text-sm font-medium text-gray-300">Description <span class="text-gray-500">(optional)</span></label>
                            <input
                                v-model="roomDescription"
                                type="text"
                                placeholder="What's this room about?"
                                class="w-full rounded-lg border border-gray-700 bg-gray-800 px-4 py-2.5 text-white placeholder-gray-500 outline-none focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
                            />
                        </div>

                        <p v-if="error" class="rounded-lg bg-red-900/40 px-4 py-2.5 text-sm text-red-400">{{ error }}</p>

                        <div class="flex gap-3 pt-2">
                            <button
                                type="button"
                                @click="showModal = false"
                                class="flex-1 rounded-lg border border-gray-700 py-2.5 font-medium text-gray-300 transition hover:border-gray-500"
                            >
                                Cancel
                            </button>
                            <button
                                type="submit"
                                :disabled="creating"
                                class="flex-1 rounded-lg bg-indigo-600 py-2.5 font-semibold text-white transition hover:bg-indigo-500 disabled:opacity-50"
                            >
                                {{ creating ? 'Creating…' : 'Create' }}
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </Transition>
    </div>
</template>

<style scoped>
.fade-enter-active,
.fade-leave-active {
    transition: opacity 0.15s ease;
}
.fade-enter-from,
.fade-leave-to {
    opacity: 0;
}
</style>
