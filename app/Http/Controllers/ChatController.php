<?php

namespace App\Http\Controllers;

use App\Events\MessageSent;
use App\Models\Message;
use App\Models\User;
use Illuminate\Http\Request;
use Inertia\Inertia;

class ChatController extends Controller
{
    /**
     * Display the chat interface.
     */
    public function index()
    {
        return Inertia::render('Chat/Index', [
            'users' => User::where('id', '!=', auth()->id())
                ->select('id', 'name', 'email')
                ->orderBy('name')
                ->get(),
            'messages' => []
        ]);
    }

    /**
     * Get messages for a conversation with pagination.
     */
    public function getMessages(Request $request, User $receiver)
    {
        $perPage = $request->input('per_page', 50);
        
        $messages = Message::where(function($query) use ($receiver) {
            $query->where('sender_id', auth()->id())
                  ->where('receiver_id', $receiver->id);
        })->orWhere(function($query) use ($receiver) {
            $query->where('sender_id', $receiver->id)
                  ->where('receiver_id', auth()->id());
        })
        ->with('sender:id,name')
        ->orderBy('created_at', 'desc')
        ->paginate($perPage);

        // Reverse the collection for proper display order
        $messages->setCollection($messages->getCollection()->reverse()->values());

        return response()->json([
            'data' => $messages->items(),
            'meta' => [
                'current_page' => $messages->currentPage(),
                'last_page' => $messages->lastPage(),
                'per_page' => $messages->perPage(),
                'total' => $messages->total(),
            ]
        ]);
    }

    /**
     * Store a new message.
     */
    public function store(Request $request)
    {
        try {
            $validated = $request->validate([
                'content' => ['required', 'string', 'max:5000'],
                'receiver_id' => ['required', 'exists:users,id', 'different:' . auth()->id()]
            ]);

            $message = auth()->user()->sentMessages()->create([
                'content' => $validated['content'],
                'receiver_id' => $validated['receiver_id']
            ]);
            
            $message->load('sender:id,name');
            
            broadcast(new MessageSent($message))->toOthers();

            return response()->json($message, 201);
        } catch (\Illuminate\Validation\ValidationException $e) {
            return response()->json([
                'error' => 'Validation failed',
                'messages' => $e->errors()
            ], 422);
        } catch (\Exception $e) {
            \Log::error('Chat Error: ' . $e->getMessage(), [
                'user_id' => auth()->id(),
                'receiver_id' => $request->input('receiver_id'),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json(['error' => 'Message could not be sent. Please try again.'], 500);
        }
    }

    /**
     * Mark a single message as read.
     */
    public function markAsRead(Message $message)
    {
        // Only the receiver can mark a message as read
        if ($message->receiver_id !== auth()->id()) {
            return response()->json(['error' => 'Unauthorized'], 403);
        }

        if (!$message->read_at) {
            $message->update(['read_at' => now()]);
        }

        return response()->json(['success' => true]);
    }

    /**
     * Mark all messages from a specific user as read.
     */
    public function markConversationAsRead(User $sender)
    {
        $updated = Message::where('sender_id', $sender->id)
            ->where('receiver_id', auth()->id())
            ->whereNull('read_at')
            ->update(['read_at' => now()]);

        return response()->json([
            'success' => true,
            'updated_count' => $updated
        ]);
    }

    /**
     * Get unread message counts for all conversations.
     */
    public function getUnreadCounts()
    {
        $counts = Message::where('receiver_id', auth()->id())
            ->whereNull('read_at')
            ->selectRaw('sender_id, count(*) as count')
            ->groupBy('sender_id')
            ->pluck('count', 'sender_id');

        return response()->json($counts);
    }
}
