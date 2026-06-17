<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Repositories\Interfaces\RoomRepositoryInterface;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class RoomController extends Controller
{
    public function __construct(private readonly RoomRepositoryInterface $rooms) {}

    public function index(): JsonResponse
    {
        return response()->json($this->rooms->all());
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name'        => 'required|string|max:100',
            'description' => 'nullable|string|max:255',
        ]);

        $data['created_by'] = auth('api')->id();
        $room = $this->rooms->create($data);

        return response()->json($room->load('creator'), 201);
    }
}
