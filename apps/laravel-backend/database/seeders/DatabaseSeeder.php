<?php

namespace Database\Seeders;

use App\Models\User;
use App\Models\Post;
use App\Models\Comment;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // Create admin user
        $admin = User::factory()->create([
            'name' => 'Admin User',
            'email' => 'admin@example.com',
            'email_verified_at' => now(),
        ]);

        // Create test users
        $users = User::factory(10)->create();
        $allUsers = $users->push($admin);

        // Create posts for each user
        $allUsers->each(function ($user) {
            $posts = Post::factory(rand(2, 5))->create([
                'user_id' => $user->id,
            ]);

            // Create comments for each post
            $posts->each(function ($post) use ($allUsers) {
                Comment::factory(rand(0, 3))->create([
                    'post_id' => $post->id,
                    'user_id' => $allUsers->random()->id,
                ]);
            });
        });

        $this->command->info('Database seeded successfully!');
        $this->command->info('Admin user: admin@example.com');
        $this->command->info('Total users: ' . $allUsers->count());
        $this->command->info('Total posts: ' . Post::count());
        $this->command->info('Total comments: ' . Comment::count());
    }
}