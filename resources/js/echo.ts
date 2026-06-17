import axios from 'axios';
import Echo from 'laravel-echo';
import Pusher from 'pusher-js';

(window as unknown as { Pusher: typeof Pusher }).Pusher = Pusher;

const echo = new Echo({
    broadcaster: 'reverb',
    key: import.meta.env.VITE_REVERB_APP_KEY as string,
    wsHost: import.meta.env.VITE_REVERB_HOST as string,
    wsPort: Number(import.meta.env.VITE_REVERB_PORT ?? 8080),
    wssPort: Number(import.meta.env.VITE_REVERB_PORT ?? 8080),
    forceTLS: (import.meta.env.VITE_REVERB_SCHEME ?? 'http') === 'https',
    enabledTransports: ['ws', 'wss'],
    authorizer: (channel: { name: string }) => ({
        authorize: (socketId: string, callback: (error: unknown, data: unknown) => void) => {
            axios
                .post(
                    '/api/broadcasting/auth',
                    { socket_id: socketId, channel_name: channel.name },
                    {
                        headers: {
                            Authorization: `Bearer ${localStorage.getItem('token')}`,
                            Accept: 'application/json',
                        },
                    },
                )
                .then((r) => callback(null, r.data))
                .catch((e) => callback(e, null));
        },
    }),
});

export default echo;
