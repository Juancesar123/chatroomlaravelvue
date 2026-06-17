import { useAuthStore } from '@/stores/auth';
import { createRouter, createWebHistory } from 'vue-router';

const router = createRouter({
    history: createWebHistory(),
    routes: [
        {
            path: '/',
            redirect: '/rooms',
        },
        {
            path: '/login',
            name: 'login',
            component: () => import('@/pages/Login.vue'),
            meta: { guest: true },
        },
        {
            path: '/register',
            name: 'register',
            component: () => import('@/pages/Register.vue'),
            meta: { guest: true },
        },
        {
            path: '/rooms',
            name: 'rooms',
            component: () => import('@/pages/Rooms.vue'),
            meta: { requiresAuth: true },
        },
        {
            path: '/rooms/:id',
            name: 'chat',
            component: () => import('@/pages/Chat.vue'),
            meta: { requiresAuth: true },
        },
    ],
});

router.beforeEach((to) => {
    const auth = useAuthStore();

    if (to.meta.requiresAuth && !auth.isAuthenticated) {
        return { name: 'login' };
    }
    if (to.meta.guest && auth.isAuthenticated) {
        return { name: 'rooms' };
    }
});

export default router;
