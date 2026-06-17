<?php

use Illuminate\Support\Facades\Broadcast;

Broadcast::channel('App.Models.User.{id}', function ($user, $id) {
    return (int) $user->id === (int) $id;
});

// Presence channel — returns user data so Echo can track who is online
Broadcast::channel('chat.{roomId}', function ($user) {
    return ['id' => $user->id, 'name' => $user->name];
});
