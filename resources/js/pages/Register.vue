<script setup lang="ts">
import { useAuthStore } from '@/stores/auth';
import { ref } from 'vue';
import { useRouter } from 'vue-router';

const router = useRouter();
const auth = useAuthStore();

const name = ref('');
const email = ref('');
const password = ref('');
const passwordConfirmation = ref('');
const error = ref('');
const loading = ref(false);

async function submit() {
    error.value = '';
    loading.value = true;
    try {
        await auth.register(name.value, email.value, password.value, passwordConfirmation.value);
        router.push({ name: 'rooms' });
    } catch (e: unknown) {
        const err = e as { response?: { data?: { message?: string; errors?: Record<string, string[]> } } };
        const msgs = err.response?.data?.errors;
        error.value = msgs
            ? Object.values(msgs).flat().join(' ')
            : (err.response?.data?.message ?? 'Registration failed');
    } finally {
        loading.value = false;
    }
}
</script>

<template>
    <div class="flex min-h-screen items-center justify-center bg-gray-950">
        <div class="w-full max-w-md rounded-2xl bg-gray-900 p-8 shadow-2xl">
            <h1 class="mb-2 text-center text-3xl font-bold text-white">Create account</h1>
            <p class="mb-8 text-center text-sm text-gray-400">Join ChatRoom today</p>

            <form @submit.prevent="submit" class="space-y-5">
                <div>
                    <label class="mb-1.5 block text-sm font-medium text-gray-300">Name</label>
                    <input
                        v-model="name"
                        type="text"
                        required
                        placeholder="Your name"
                        class="w-full rounded-lg border border-gray-700 bg-gray-800 px-4 py-2.5 text-white placeholder-gray-500 outline-none transition focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
                    />
                </div>
                <div>
                    <label class="mb-1.5 block text-sm font-medium text-gray-300">Email</label>
                    <input
                        v-model="email"
                        type="email"
                        required
                        placeholder="you@example.com"
                        class="w-full rounded-lg border border-gray-700 bg-gray-800 px-4 py-2.5 text-white placeholder-gray-500 outline-none transition focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
                    />
                </div>
                <div>
                    <label class="mb-1.5 block text-sm font-medium text-gray-300">Password</label>
                    <input
                        v-model="password"
                        type="password"
                        required
                        placeholder="••••••••"
                        class="w-full rounded-lg border border-gray-700 bg-gray-800 px-4 py-2.5 text-white placeholder-gray-500 outline-none transition focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
                    />
                </div>
                <div>
                    <label class="mb-1.5 block text-sm font-medium text-gray-300">Confirm password</label>
                    <input
                        v-model="passwordConfirmation"
                        type="password"
                        required
                        placeholder="••••••••"
                        class="w-full rounded-lg border border-gray-700 bg-gray-800 px-4 py-2.5 text-white placeholder-gray-500 outline-none transition focus:border-indigo-500 focus:ring-2 focus:ring-indigo-500/20"
                    />
                </div>

                <p v-if="error" class="rounded-lg bg-red-900/40 px-4 py-2.5 text-sm text-red-400">{{ error }}</p>

                <button
                    type="submit"
                    :disabled="loading"
                    class="w-full rounded-lg bg-indigo-600 py-2.5 font-semibold text-white transition hover:bg-indigo-500 disabled:opacity-50"
                >
                    {{ loading ? 'Creating account…' : 'Create account' }}
                </button>
            </form>

            <p class="mt-6 text-center text-sm text-gray-500">
                Already have an account?
                <router-link to="/login" class="text-indigo-400 hover:text-indigo-300">Sign in</router-link>
            </p>
        </div>
    </div>
</template>
