<?php

namespace App\Repositories;

use App\Models\Room;
use App\Repositories\Interfaces\RoomRepositoryInterface;
use Illuminate\Database\Eloquent\Collection;

class RoomRepository implements RoomRepositoryInterface
{
    public function all(): Collection
    {
        return Room::with('creator')->latest()->get();
    }

    public function findById(int $id): ?Room
    {
        return Room::with('creator')->find($id);
    }

    public function create(array $data): Room
    {
        return Room::create($data);
    }

    public function delete(int $id): bool
    {
        return (bool) Room::destroy($id);
    }
}
