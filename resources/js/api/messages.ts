import type { Message } from '@/types';
import api from './axios';

export const messagesApi = {
    getByRoom: (roomId: number) =>
        api.get<Message[]>(`/rooms/${roomId}/messages`),

    send: (data: { room_id: number; content: string }) =>
        api.post<Message>('/messages', data),
};
