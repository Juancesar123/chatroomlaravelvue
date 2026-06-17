import type { AuthResponse, User } from '@/types';
import api from './axios';

export const authApi = {
    register: (data: { name: string; email: string; password: string; password_confirmation: string }) =>
        api.post<AuthResponse>('/auth/register', data),

    login: (data: { email: string; password: string }) =>
        api.post<AuthResponse>('/auth/login', data),

    logout: () => api.post('/auth/logout'),

    me: () => api.get<User>('/auth/me'),
};
