<?php

namespace App\Repositories;

use App\Models\Message;
use App\Repositories\Interfaces\MessageRepositoryInterface;
use Illuminate\Database\Eloquent\Collection;

class MessageRepository implements MessageRepositoryInterface
{
    public function getByRoom(int $roomId): Collection
    {
        return Message::with('user')
            ->where('room_id', $roomId)
            ->oldest()
            ->get();
    }

    public function create(array $data): Message
    {
        return Message::create($data);
    }
}
