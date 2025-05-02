<?php

use App\Models\User;
use Illuminate\Support\Facades\Broadcast;

/*
|--------------------------------------------------------------------------
| Broadcast Channels
|--------------------------------------------------------------------------
|
| Here you may register all of the event broadcasting channels that your
| application supports. The given channel authorization callbacks are
| used to check if an authenticated user can listen to the channel.
|
*/

/**
 * User-specific private channel for notifications
 */
Broadcast::channel('App.Models.User.{id}', function ($user, $id) {
    return (int) $user->id === (int) $id;
});

/**
 * Presence channel for tracking online users
 */
Broadcast::channel('presence-chat', function ($user) {
    return [
        'id' => $user->id, 
        'name' => $user->name
    ];
});

/**
 * Private chat channel between two users
 * Channel name uses sorted user IDs for consistency
 */
Broadcast::channel('chat.{user1}.{user2}', function ($user, $user1, $user2) {
    // User must be one of the participants in the conversation
    $userId = (int) $user->id;
    $user1Id = (int) $user1;
    $user2Id = (int) $user2;
    
    if ($userId === $user1Id || $userId === $user2Id) {
        return [
            'id' => $user->id,
            'name' => $user->name
        ];
    }
    
    return false;
});
