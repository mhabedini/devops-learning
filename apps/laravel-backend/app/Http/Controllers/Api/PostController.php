<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Post;
use App\Models\Comment;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;

class PostController extends Controller
{
    /**
     * Display a listing of posts
     *
     * @param Request $request
     * @return JsonResponse
     */
    public function index(Request $request): JsonResponse
    {
        $posts = Post::with('user:id,name,email')
            ->withCount('comments')
            ->when($request->search, function ($query, $search) {
                $query->where('title', 'like', "%{$search}%")
                    ->orWhere('content', 'like', "%{$search}%");
            })
            ->when($request->user_id, function ($query, $userId) {
                $query->where('user_id', $userId);
            })
            ->orderBy('created_at', 'desc')
            ->paginate($request->per_page ?? 15);

        return response()->json($posts);
    }

    /**
     * Store a newly created post
     *
     * @param Request $request
     * @return JsonResponse
     */
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'title' => 'required|string|max:255',
            'content' => 'required|string',
            'published' => 'boolean',
        ]);

        $post = $request->user()->posts()->create($validated);

        return response()->json([
            'post' => $post->load('user:id,name,email'),
            'message' => 'Post created successfully'
        ], 201);
    }

    /**
     * Display the specified post
     *
     * @param Post $post
     * @return JsonResponse
     */
    public function show(Post $post): JsonResponse
    {
        $post->load('user:id,name,email', 'comments.user:id,name,email');
        $post->loadCount('comments');

        return response()->json([
            'post' => $post
        ]);
    }

    /**
     * Update the specified post
     *
     * @param Request $request
     * @param Post $post
     * @return JsonResponse
     */
    public function update(Request $request, Post $post): JsonResponse
    {
        $this->authorize('update', $post);

        $validated = $request->validate([
            'title' => 'sometimes|string|max:255',
            'content' => 'sometimes|string',
            'published' => 'boolean',
        ]);

        $post->update($validated);

        return response()->json([
            'post' => $post->load('user:id,name,email'),
            'message' => 'Post updated successfully'
        ]);
    }

    /**
     * Remove the specified post
     *
     * @param Post $post
     * @return JsonResponse
     */
    public function destroy(Post $post): JsonResponse
    {
        $this->authorize('delete', $post);

        $post->delete();

        return response()->json([
            'message' => 'Post deleted successfully'
        ]);
    }

    /**
     * Get comments for a post
     *
     * @param Post $post
     * @return JsonResponse
     */
    public function comments(Post $post): JsonResponse
    {
        $comments = $post->comments()
            ->with('user:id,name,email')
            ->orderBy('created_at', 'desc')
            ->paginate(15);

        return response()->json($comments);
    }

    /**
     * Store a comment for a post
     *
     * @param Request $request
     * @param Post $post
     * @return JsonResponse
     */
    public function storeComment(Request $request, Post $post): JsonResponse
    {
        $validated = $request->validate([
            'content' => 'required|string',
        ]);

        $comment = $post->comments()->create([
            'content' => $validated['content'],
            'user_id' => $request->user()->id,
        ]);

        return response()->json([
            'comment' => $comment->load('user:id,name,email'),
            'message' => 'Comment created successfully'
        ], 201);
    }
}