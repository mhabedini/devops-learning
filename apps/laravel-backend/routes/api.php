<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\HealthController;
use App\Http\Controllers\Api\UserController;
use App\Http\Controllers\Api\PostController;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
|
| Here is where you can register API routes for your application. These
| routes are loaded by the RouteServiceProvider and all of them will
| be assigned to the "api" middleware group. Make something great!
|
*/

// Health check routes
Route::get('/health', [HealthController::class, 'index']);
Route::get('/health/detailed', [HealthController::class, 'detailed']);

// API versioning
Route::prefix('v1')->group(function () {
    // Public routes
    Route::post('/login', [UserController::class, 'login']);
    Route::post('/register', [UserController::class, 'register']);
    
    // Protected routes
    Route::middleware('auth:sanctum')->group(function () {
        // User routes
        Route::get('/user', [UserController::class, 'profile']);
        Route::put('/user', [UserController::class, 'updateProfile']);
        Route::post('/logout', [UserController::class, 'logout']);
        
        // Post routes
        Route::apiResource('posts', PostController::class);
        Route::get('/posts/{post}/comments', [PostController::class, 'comments']);
        Route::post('/posts/{post}/comments', [PostController::class, 'storeComment']);
    });
});

// Fallback route for API 404s
Route::fallback(function () {
    return response()->json([
        'message' => 'API endpoint not found. Please check the URL and try again.'
    ], 404);
});