<?php

namespace App\Repositories\Interfaces;

use App\Models\Room;
use Illuminate\Database\Eloquent\Collection;

interface RoomRepositoryInterface
{
    public function all(): Collection;

    public function findById(int $id): ?Room;

    public function create(array $data): Room;

    public function delete(int $id): bool;
}
