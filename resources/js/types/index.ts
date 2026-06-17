export interface User {
    id: number;
    name: string;
    email: string;
    created_at: string;
    updated_at: string;
}

export interface Room {
    id: number;
    name: string;
    description: string | null;
    created_by: number;
    creator?: User;
    created_at: string;
    updated_at: string;
}

export interface Message {
    id: number;
    room_id: number;
    user_id: number;
    content: string;
    user: User;
    created_at: string;
    updated_at: string;
}

export interface AuthResponse {
    user: User;
    token: string;
}
