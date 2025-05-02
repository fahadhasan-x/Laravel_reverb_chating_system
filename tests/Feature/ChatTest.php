<?php

namespace Tests\Feature;

use App\Events\MessageSent;
use App\Models\Message;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Event;
use Tests\TestCase;

class ChatTest extends TestCase
{
    use RefreshDatabase;

    /**
     * Test that authenticated users can access the chat page.
     */
    public function test_authenticated_user_can_access_chat(): void
    {
        $user = User::factory()->create();

        $response = $this->actingAs($user)->get('/chat');

        $response->assertStatus(200);
    }

    /**
     * Test that unauthenticated users cannot access the chat page.
     */
    public function test_guest_cannot_access_chat(): void
    {
        $response = $this->get('/chat');

        $response->assertRedirect('/login');
    }

    /**
     * Test that users can send messages.
     */
    public function test_user_can_send_message(): void
    {
        Event::fake([MessageSent::class]);

        $sender = User::factory()->create();
        $receiver = User::factory()->create();

        $response = $this->actingAs($sender)->postJson('/chat/messages', [
            'content' => 'Hello, how are you?',
            'receiver_id' => $receiver->id,
        ]);

        $response->assertStatus(201);
        $response->assertJsonStructure([
            'id',
            'content',
            'sender_id',
            'receiver_id',
            'created_at',
            'updated_at',
        ]);

        $this->assertDatabaseHas('messages', [
            'content' => 'Hello, how are you?',
            'sender_id' => $sender->id,
            'receiver_id' => $receiver->id,
        ]);

        Event::assertDispatched(MessageSent::class);
    }

    /**
     * Test that message content is required.
     */
    public function test_message_content_is_required(): void
    {
        $sender = User::factory()->create();
        $receiver = User::factory()->create();

        $response = $this->actingAs($sender)->postJson('/chat/messages', [
            'content' => '',
            'receiver_id' => $receiver->id,
        ]);

        $response->assertStatus(422);
    }

    /**
     * Test that receiver_id is required.
     */
    public function test_receiver_id_is_required(): void
    {
        $sender = User::factory()->create();

        $response = $this->actingAs($sender)->postJson('/chat/messages', [
            'content' => 'Hello!',
        ]);

        $response->assertStatus(422);
    }

    /**
     * Test that users cannot send messages to themselves.
     */
    public function test_user_cannot_send_message_to_self(): void
    {
        $user = User::factory()->create();

        $response = $this->actingAs($user)->postJson('/chat/messages', [
            'content' => 'Hello!',
            'receiver_id' => $user->id,
        ]);

        $response->assertStatus(422);
    }

    /**
     * Test that users can get messages from a conversation.
     */
    public function test_user_can_get_conversation_messages(): void
    {
        $user1 = User::factory()->create();
        $user2 = User::factory()->create();

        // Create messages between users
        Message::factory()->create([
            'sender_id' => $user1->id,
            'receiver_id' => $user2->id,
            'content' => 'Hello from user1',
        ]);

        Message::factory()->create([
            'sender_id' => $user2->id,
            'receiver_id' => $user1->id,
            'content' => 'Hello from user2',
        ]);

        $response = $this->actingAs($user1)->getJson("/chat/messages/{$user2->id}");

        $response->assertStatus(200);
        $response->assertJsonStructure([
            'data',
            'meta' => [
                'current_page',
                'last_page',
                'per_page',
                'total',
            ],
        ]);
        $this->assertCount(2, $response->json('data'));
    }

    /**
     * Test that messages are paginated.
     */
    public function test_messages_are_paginated(): void
    {
        $user1 = User::factory()->create();
        $user2 = User::factory()->create();

        // Create 60 messages
        Message::factory()->count(60)->create([
            'sender_id' => $user1->id,
            'receiver_id' => $user2->id,
        ]);

        $response = $this->actingAs($user1)->getJson("/chat/messages/{$user2->id}?per_page=50");

        $response->assertStatus(200);
        $this->assertCount(50, $response->json('data'));
        $this->assertEquals(2, $response->json('meta.last_page'));
    }

    /**
     * Test that users can mark a message as read.
     */
    public function test_receiver_can_mark_message_as_read(): void
    {
        $sender = User::factory()->create();
        $receiver = User::factory()->create();

        $message = Message::factory()->create([
            'sender_id' => $sender->id,
            'receiver_id' => $receiver->id,
            'read_at' => null,
        ]);

        $response = $this->actingAs($receiver)
            ->patchJson("/chat/messages/{$message->id}/read");

        $response->assertStatus(200);
        $response->assertJson(['success' => true]);

        $this->assertNotNull($message->fresh()->read_at);
    }

    /**
     * Test that sender cannot mark their own message as read.
     */
    public function test_sender_cannot_mark_own_message_as_read(): void
    {
        $sender = User::factory()->create();
        $receiver = User::factory()->create();

        $message = Message::factory()->create([
            'sender_id' => $sender->id,
            'receiver_id' => $receiver->id,
        ]);

        $response = $this->actingAs($sender)
            ->patchJson("/chat/messages/{$message->id}/read");

        $response->assertStatus(403);
    }

    /**
     * Test that users can mark entire conversation as read.
     */
    public function test_user_can_mark_conversation_as_read(): void
    {
        $sender = User::factory()->create();
        $receiver = User::factory()->create();

        // Create unread messages
        Message::factory()->count(5)->create([
            'sender_id' => $sender->id,
            'receiver_id' => $receiver->id,
            'read_at' => null,
        ]);

        $response = $this->actingAs($receiver)
            ->patchJson("/chat/messages/read/{$sender->id}");

        $response->assertStatus(200);
        $response->assertJson(['success' => true, 'updated_count' => 5]);

        $unreadCount = Message::where('sender_id', $sender->id)
            ->where('receiver_id', $receiver->id)
            ->whereNull('read_at')
            ->count();

        $this->assertEquals(0, $unreadCount);
    }

    /**
     * Test that users can get unread message counts.
     */
    public function test_user_can_get_unread_counts(): void
    {
        $user1 = User::factory()->create();
        $user2 = User::factory()->create();
        $user3 = User::factory()->create();

        // Create unread messages from user2
        Message::factory()->count(3)->create([
            'sender_id' => $user2->id,
            'receiver_id' => $user1->id,
            'read_at' => null,
        ]);

        // Create unread messages from user3
        Message::factory()->count(5)->create([
            'sender_id' => $user3->id,
            'receiver_id' => $user1->id,
            'read_at' => null,
        ]);

        $response = $this->actingAs($user1)->getJson('/chat/unread');

        $response->assertStatus(200);
        $response->assertJson([
            $user2->id => 3,
            $user3->id => 5,
        ]);
    }

    /**
     * Test message content length validation.
     */
    public function test_message_content_max_length(): void
    {
        $sender = User::factory()->create();
        $receiver = User::factory()->create();

        $response = $this->actingAs($sender)->postJson('/chat/messages', [
            'content' => str_repeat('a', 5001),
            'receiver_id' => $receiver->id,
        ]);

        $response->assertStatus(422);
    }

    /**
     * Test receiver must exist.
     */
    public function test_receiver_must_exist(): void
    {
        $sender = User::factory()->create();

        $response = $this->actingAs($sender)->postJson('/chat/messages', [
            'content' => 'Hello!',
            'receiver_id' => 99999,
        ]);

        $response->assertStatus(422);
    }
}
