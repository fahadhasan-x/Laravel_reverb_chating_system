<script setup>
import { ref, onMounted, onUnmounted, nextTick, watch, computed } from 'vue';
import AuthenticatedLayout from '@/Layouts/AuthenticatedLayout.vue';
import { Head } from '@inertiajs/vue3';
import debounce from 'lodash/debounce';

const props = defineProps({
    users: Array,
    auth: Object
});

// State
const messages = ref([]);
const newMessage = ref('');
const selectedUser = ref(null);
const activeUsers = ref([]);
const isLoading = ref(false);
const isSending = ref(false);
const error = ref(null);
const typingUsers = ref({});
const isTyping = ref(false);
const messagesContainer = ref(null);
const currentChannel = ref(null);

// Pagination
const pagination = ref({
    currentPage: 1,
    lastPage: 1,
    perPage: 50,
    total: 0,
    hasMore: false
});
const isLoadingMore = ref(false);

// Computed
const sortedMessages = computed(() => {
    return [...messages.value].sort((a, b) => 
        new Date(a.created_at) - new Date(b.created_at)
    );
});

const unreadCount = computed(() => {
    return (userId) => {
        return messages.value.filter(
            m => m.sender_id === userId && !m.read_at
        ).length;
    };
});

// Clear error after 5 seconds
watch(error, (newError) => {
    if (newError) {
        setTimeout(() => {
            error.value = null;
        }, 5000);
    }
});

// Scroll to bottom when new messages arrive
watch(sortedMessages, async () => {
    await nextTick();
    scrollToBottom();
}, { deep: true });

const scrollToBottom = () => {
    if (messagesContainer.value) {
        messagesContainer.value.scrollTop = messagesContainer.value.scrollHeight;
    }
};

const leaveCurrentChannel = () => {
    if (currentChannel.value && window.Echo) {
        window.Echo.leave(currentChannel.value);
        currentChannel.value = null;
    }
};

const loadMessages = async (user, page = 1, append = false) => {
    if (page === 1) {
        selectedUser.value = user;
        isLoading.value = true;
        error.value = null;
    } else {
        isLoadingMore.value = true;
    }
    
    try {
        // Leave previous channel
        leaveCurrentChannel();
        
        // Create unique channel name (always use smaller ID first for consistency)
        const ids = [props.auth.user.id, user.id].sort((a, b) => a - b);
        const channelName = `chat.${ids[0]}.${ids[1]}`;
        currentChannel.value = channelName;
        
        // Join the chat channel - single channel for both users
        window.Echo.join(channelName)
            .listen('MessageSent', (e) => {
                // Prevent duplicate messages
                if (!messages.value.find(m => m.id === e.message.id)) {
                    messages.value.push(e.message);
                    // Auto mark as read if we're the receiver
                    if (e.message.receiver_id === props.auth.user.id) {
                        markAsRead(e.message.id);
                    }
                }
            })
            .listenForWhisper('typing', (e) => {
                typingUsers.value[e.userId] = true;
                // Clear typing indicator after 3 seconds
                setTimeout(() => {
                    delete typingUsers.value[e.userId];
                }, 3000);
            })
            .listenForWhisper('stopTyping', (e) => {
                delete typingUsers.value[e.userId];
            });
        
        const response = await axios.get(`/chat/messages/${user.id}`, {
            params: { page, per_page: pagination.value.perPage }
        });
        
        if (append) {
            messages.value = [...response.data.data, ...messages.value];
        } else {
            messages.value = response.data.data || response.data;
        }
        
        // Update pagination if available
        if (response.data.meta) {
            pagination.value = {
                currentPage: response.data.meta.current_page,
                lastPage: response.data.meta.last_page,
                perPage: response.data.meta.per_page,
                total: response.data.meta.total,
                hasMore: response.data.meta.current_page < response.data.meta.last_page
            };
        }
        
        // Mark unread messages as read
        markConversationAsRead(user.id);
        
    } catch (err) {
        console.error('Error loading messages:', err);
        error.value = 'Failed to load messages. Please try again.';
    } finally {
        isLoading.value = false;
        isLoadingMore.value = false;
    }
};

const loadMoreMessages = async () => {
    if (!selectedUser.value || isLoadingMore.value || !pagination.value.hasMore) return;
    await loadMessages(selectedUser.value, pagination.value.currentPage + 1, true);
};

const sendMessage = async () => {
    if (!newMessage.value.trim() || !selectedUser.value || isSending.value) return;
    
    isSending.value = true;
    error.value = null;
    
    const messageContent = newMessage.value;
    newMessage.value = '';
    
    // Stop typing indicator
    stopTyping();
    
    try {
        const response = await axios.post('/chat/messages', {
            content: messageContent,
            receiver_id: selectedUser.value.id
        });
        
        // Only add if not already in the list (prevent duplicates from broadcast)
        if (!messages.value.find(m => m.id === response.data.id)) {
            messages.value.push(response.data);
        }
    } catch (err) {
        console.error('Error sending message:', err);
        error.value = 'Failed to send message. Please try again.';
        // Restore the message so user doesn't lose it
        newMessage.value = messageContent;
    } finally {
        isSending.value = false;
    }
};

const markAsRead = async (messageId) => {
    try {
        await axios.patch(`/chat/messages/${messageId}/read`);
    } catch (err) {
        console.error('Error marking message as read:', err);
    }
};

const markConversationAsRead = async (userId) => {
    try {
        await axios.patch(`/chat/messages/read/${userId}`);
    } catch (err) {
        console.error('Error marking conversation as read:', err);
    }
};

// Typing indicator
const emitTyping = debounce(() => {
    if (currentChannel.value && window.Echo) {
        window.Echo.join(currentChannel.value)
            .whisper('typing', { userId: props.auth.user.id });
    }
}, 300);

const stopTyping = () => {
    if (currentChannel.value && window.Echo) {
        window.Echo.join(currentChannel.value)
            .whisper('stopTyping', { userId: props.auth.user.id });
    }
    isTyping.value = false;
};

const handleTyping = () => {
    if (!isTyping.value) {
        isTyping.value = true;
    }
    emitTyping();
};

const isOwnMessage = (message) => {
    return message.sender_id === props.auth.user.id;
};

const isUserTyping = computed(() => {
    return selectedUser.value && typingUsers.value[selectedUser.value.id];
});

const formatTime = (dateString) => {
    const date = new Date(dateString);
    const now = new Date();
    const diff = now - date;
    const days = Math.floor(diff / (1000 * 60 * 60 * 24));
    
    if (days === 0) {
        return date.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
    } else if (days === 1) {
        return 'Yesterday';
    } else if (days < 7) {
        return date.toLocaleDateString([], { weekday: 'short' });
    }
    return date.toLocaleDateString([], { month: 'short', day: 'numeric' });
};

onMounted(() => {
    // Join presence channel for online/offline status
    window.Echo.join('presence-chat')
        .here((users) => {
            activeUsers.value = users;
        })
        .joining((user) => {
            if (!activeUsers.value.find(u => u.id === user.id)) {
                activeUsers.value.push(user);
            }
        })
        .leaving((user) => {
            activeUsers.value = activeUsers.value.filter(u => u.id !== user.id);
        });
});

onUnmounted(() => {
    leaveCurrentChannel();
    if (window.Echo) {
        window.Echo.leave('presence-chat');
    }
});
</script>

<template>
    <Head title="Chat" />

    <AuthenticatedLayout>
        <template #header>
            <div class="flex justify-between items-center">
                <h2 class="text-xl font-semibold leading-tight text-gray-800">
                    Messages
                </h2>
            </div>
        </template>

        <div class="py-12">
            <div class="mx-auto max-w-7xl sm:px-6 lg:px-8">
                <!-- Error Alert -->
                <Transition
                    enter-active-class="transition ease-out duration-200"
                    enter-from-class="opacity-0 transform -translate-y-2"
                    enter-to-class="opacity-100 transform translate-y-0"
                    leave-active-class="transition ease-in duration-150"
                    leave-from-class="opacity-100 transform translate-y-0"
                    leave-to-class="opacity-0 transform -translate-y-2"
                >
                    <div v-if="error" class="mb-4 bg-red-50 border-l-4 border-red-400 p-4 rounded-r-lg">
                        <div class="flex">
                            <div class="flex-shrink-0">
                                <svg class="h-5 w-5 text-red-400" viewBox="0 0 20 20" fill="currentColor">
                                    <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clip-rule="evenodd" />
                                </svg>
                            </div>
                            <div class="ml-3">
                                <p class="text-sm text-red-700">{{ error }}</p>
                            </div>
                            <div class="ml-auto pl-3">
                                <button @click="error = null" class="text-red-400 hover:text-red-600">
                                    <svg class="h-5 w-5" viewBox="0 0 20 20" fill="currentColor">
                                        <path fill-rule="evenodd" d="M4.293 4.293a1 1 0 011.414 0L10 8.586l4.293-4.293a1 1 0 111.414 1.414L11.414 10l4.293 4.293a1 1 0 01-1.414 1.414L10 11.414l-4.293 4.293a1 1 0 01-1.414-1.414L8.586 10 4.293 5.707a1 1 0 010-1.414z" clip-rule="evenodd" />
                                    </svg>
                                </button>
                            </div>
                        </div>
                    </div>
                </Transition>

                <div class="bg-white overflow-hidden shadow-sm sm:rounded-lg">
                    <div class="flex h-[600px]">
                        <!-- Users List -->
                        <div class="w-1/4 border-r border-gray-200 overflow-y-auto">
                            <div class="p-4">
                                <h3 class="font-semibold mb-4 text-gray-700">Contacts</h3>
                                <div class="space-y-2">
                                    <button
                                        v-for="user in users"
                                        :key="user.id"
                                        @click="loadMessages(user)"
                                        class="w-full p-3 flex items-center space-x-3 hover:bg-gray-50 rounded-lg transition-colors duration-150"
                                        :class="{'bg-indigo-50 border-l-4 border-indigo-500': selectedUser?.id === user.id}"
                                    >
                                        <!-- Avatar -->
                                        <div class="relative">
                                            <div class="w-10 h-10 rounded-full bg-indigo-100 flex items-center justify-center">
                                                <span class="text-indigo-600 font-semibold text-sm">
                                                    {{ user.name.charAt(0).toUpperCase() }}
                                                </span>
                                            </div>
                                            <!-- Online indicator -->
                                            <span 
                                                v-if="activeUsers.find(u => u.id === user.id)"
                                                class="absolute bottom-0 right-0 w-3 h-3 bg-green-400 border-2 border-white rounded-full"
                                            ></span>
                                        </div>
                                        <div class="flex-1 text-left">
                                            <p class="font-medium text-gray-900">{{ user.name }}</p>
                                            <p class="text-xs" :class="activeUsers.find(u => u.id === user.id) ? 'text-green-500' : 'text-gray-400'">
                                                {{ activeUsers.find(u => u.id === user.id) ? 'Online' : 'Offline' }}
                                            </p>
                                        </div>
                                    </button>
                                </div>
                            </div>
                        </div>

                        <!-- Chat Area -->
                        <div class="flex-1 flex flex-col">
                            <!-- Chat Header -->
                            <div v-if="selectedUser" class="p-4 border-b bg-gray-50 flex items-center space-x-3">
                                <div class="relative">
                                    <div class="w-10 h-10 rounded-full bg-indigo-100 flex items-center justify-center">
                                        <span class="text-indigo-600 font-semibold">
                                            {{ selectedUser.name.charAt(0).toUpperCase() }}
                                        </span>
                                    </div>
                                    <span 
                                        v-if="activeUsers.find(u => u.id === selectedUser.id)"
                                        class="absolute bottom-0 right-0 w-3 h-3 bg-green-400 border-2 border-white rounded-full"
                                    ></span>
                                </div>
                                <div>
                                    <h3 class="font-medium text-gray-900">{{ selectedUser.name }}</h3>
                                    <p class="text-xs text-gray-500">
                                        <template v-if="isUserTyping">
                                            <span class="text-indigo-500 animate-pulse">typing...</span>
                                        </template>
                                        <template v-else>
                                            {{ activeUsers.find(u => u.id === selectedUser.id) ? 'Online' : 'Offline' }}
                                        </template>
                                    </p>
                                </div>
                            </div>

                            <!-- Messages -->
                            <div 
                                ref="messagesContainer"
                                class="flex-1 p-4 overflow-y-auto space-y-4 bg-gray-50"
                                @scroll="$event.target.scrollTop === 0 && loadMoreMessages()"
                            >
                                <!-- Loading spinner -->
                                <div v-if="isLoading" class="flex items-center justify-center h-full">
                                    <svg class="animate-spin h-8 w-8 text-indigo-500" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                                        <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                                        <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                                    </svg>
                                </div>

                                <template v-else-if="selectedUser">
                                    <!-- Load more indicator -->
                                    <div v-if="isLoadingMore" class="text-center py-2">
                                        <svg class="animate-spin h-5 w-5 text-indigo-500 mx-auto" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                                            <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                                            <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                                        </svg>
                                    </div>

                                    <!-- No messages -->
                                    <div v-if="sortedMessages.length === 0" class="flex items-center justify-center h-full text-gray-400">
                                        <div class="text-center">
                                            <svg class="mx-auto h-12 w-12 text-gray-300" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M8 12h.01M12 12h.01M16 12h.01M21 12c0 4.418-4.03 8-9 8a9.863 9.863 0 01-4.255-.949L3 20l1.395-3.72C3.512 15.042 3 13.574 3 12c0-4.418 4.03-8 9-8s9 3.582 9 8z" />
                                            </svg>
                                            <p class="mt-2">No messages yet. Start the conversation!</p>
                                        </div>
                                    </div>

                                    <!-- Messages list -->
                                    <div 
                                        v-for="message in sortedMessages" 
                                        :key="message.id" 
                                        class="flex"
                                        :class="isOwnMessage(message) ? 'justify-end' : 'justify-start'"
                                    >
                                        <div 
                                            class="max-w-[70%] rounded-2xl px-4 py-2 shadow-sm"
                                            :class="isOwnMessage(message) ? 
                                                'bg-indigo-500 text-white rounded-br-md' : 
                                                'bg-white text-gray-900 rounded-bl-md'"
                                        >
                                            <p class="break-words">{{ message.content }}</p>
                                            <div class="flex items-center justify-end space-x-1 mt-1">
                                                <p class="text-xs" :class="isOwnMessage(message) ? 'text-indigo-200' : 'text-gray-400'">
                                                    {{ formatTime(message.created_at) }}
                                                </p>
                                                <!-- Read receipt for own messages -->
                                                <template v-if="isOwnMessage(message)">
                                                    <svg v-if="message.read_at" class="w-4 h-4 text-indigo-200" fill="currentColor" viewBox="0 0 20 20">
                                                        <path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd" />
                                                        <path fill-rule="evenodd" d="M12.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd" transform="translate(4, 0)" />
                                                    </svg>
                                                    <svg v-else class="w-4 h-4 text-indigo-300" fill="currentColor" viewBox="0 0 20 20">
                                                        <path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd" />
                                                    </svg>
                                                </template>
                                            </div>
                                        </div>
                                    </div>

                                    <!-- Typing indicator -->
                                    <div v-if="isUserTyping" class="flex justify-start">
                                        <div class="bg-white rounded-2xl rounded-bl-md px-4 py-3 shadow-sm">
                                            <div class="flex space-x-1">
                                                <div class="w-2 h-2 bg-gray-400 rounded-full animate-bounce" style="animation-delay: 0ms"></div>
                                                <div class="w-2 h-2 bg-gray-400 rounded-full animate-bounce" style="animation-delay: 150ms"></div>
                                                <div class="w-2 h-2 bg-gray-400 rounded-full animate-bounce" style="animation-delay: 300ms"></div>
                                            </div>
                                        </div>
                                    </div>
                                </template>

                                <div v-else class="flex items-center justify-center h-full text-gray-500">
                                    <div class="text-center">
                                        <svg class="mx-auto h-16 w-16 text-gray-300" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M17 8h2a2 2 0 012 2v6a2 2 0 01-2 2h-2v4l-4-4H9a1.994 1.994 0 01-1.414-.586m0 0L11 14h4a2 2 0 002-2V6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2v4l.586-.586z" />
                                        </svg>
                                        <p class="mt-4 text-lg">Select a contact to start messaging</p>
                                    </div>
                                </div>
                            </div>

                            <!-- Input Area -->
                            <div v-if="selectedUser" class="border-t border-gray-200 p-4 bg-white">
                                <div class="flex space-x-4">
                                    <input
                                        v-model="newMessage"
                                        @keyup.enter="sendMessage"
                                        @input="handleTyping"
                                        @blur="stopTyping"
                                        type="text"
                                        placeholder="Type your message..."
                                        :disabled="isSending"
                                        class="flex-1 rounded-full border-gray-300 px-6 py-3 focus:border-indigo-500 focus:ring-indigo-500 disabled:bg-gray-100 disabled:cursor-not-allowed"
                                    />
                                    <button
                                        @click="sendMessage"
                                        :disabled="isSending || !newMessage.trim()"
                                        class="px-6 py-3 bg-indigo-600 text-white rounded-full hover:bg-indigo-700 focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:ring-offset-2 transition-colors duration-150 disabled:bg-indigo-300 disabled:cursor-not-allowed flex items-center space-x-2"
                                    >
                                        <svg v-if="isSending" class="animate-spin h-5 w-5" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                                            <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                                            <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                                        </svg>
                                        <span v-else>Send</span>
                                    </button>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </AuthenticatedLayout>
</template>

<style scoped>
@keyframes bounce {
    0%, 60%, 100% {
        transform: translateY(0);
    }
    30% {
        transform: translateY(-4px);
    }
}

.animate-bounce {
    animation: bounce 1s infinite;
}
</style>
