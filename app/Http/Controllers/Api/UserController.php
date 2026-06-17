<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Repositories\Interfaces\UserRepositoryInterface;
use Illuminate\Http\JsonResponse;

class UserController extends Controller
{
    public function __construct(private readonly UserRepositoryInterface $users) {}

    public function index(): JsonResponse
    {
        return response()->json($this->users->all());
    }
}
