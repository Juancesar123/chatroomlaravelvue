import { authApi } from '@/api/auth';
import type { User } from '@/types';
import { defineStore } from 'pinia';
import { computed, ref } from 'vue';

export const useAuthStore = defineStore('auth', () => {
    const token = ref<string | null>(localStorage.getItem('token'));
    const user = ref<User | null>(
        JSON.parse(localStorage.getItem('user') ?? 'null'),
    );

    const isAuthenticated = computed(() => !!token.value);

    function setAuth(newToken: string, newUser: User) {
        token.value = newToken;
        user.value = newUser;
        localStorage.setItem('token', newToken);
        localStorage.setItem('user', JSON.stringify(newUser));
    }

    function clearAuth() {
        token.value = null;
        user.value = null;
        localStorage.removeItem('token');
        localStorage.removeItem('user');
    }

    async function login(email: string, password: string) {
        const { data } = await authApi.login({ email, password });
        setAuth(data.token, data.user);
    }

    async function register(name: string, email: string, password: string, password_confirmation: string) {
        const { data } = await authApi.register({ name, email, password, password_confirmation });
        setAuth(data.token, data.user);
    }

    async function logout() {
        try {
            await authApi.logout();
        } finally {
            clearAuth();
        }
    }

    return { token, user, isAuthenticated, login, register, logout };
});
