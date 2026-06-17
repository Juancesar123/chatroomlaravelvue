import type { Room } from '@/types';
import api from './axios';

export const roomsApi = {
    list: () => api.get<Room[]>('/rooms'),

    create: (data: { name: string; description?: string }) =>
        api.post<Room>('/rooms', data),
};
