<?php

namespace App\Http\Controllers\Api;

use App\Events\MessageSent;
use App\Http\Controllers\Controller;
use App\Repositories\Interfaces\MessageRepositoryInterface;
use App\Repositories\Interfaces\RoomRepositoryInterface;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class MessageController extends Controller
{
    public function __construct(
        private readonly MessageRepositoryInterface $messages,
        private readonly RoomRepositoryInterface $rooms,
    ) {}

    public function index(int $roomId): JsonResponse
    {
        $room = $this->rooms->findById($roomId);

        if (! $room) {
            return response()->json(['message' => 'Room not found'], 404);
        }

        return response()->json($this->messages->getByRoom($roomId));
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'room_id' => 'required|integer|exists:rooms,id',
            'content' => 'required|string|max:2000',
        ]);

        $data['user_id'] = auth('api')->id();
        $message = $this->messages->create($data);
        $message->load('user');

        broadcast(new MessageSent($message));

        return response()->json($message, 201);
    }
}
