<?php

namespace Database\Seeders;
use App\Models\Course;
use App\Models\Lesson;
use Illuminate\Database\Seeder;

class CourseSeeder extends Seeder
{

    public function run(): void
    {
        $course = Course::create([
            'name' => 'Laravel 12 Basics',
            'description' => 'Intro to Laravel routing, controllers, Eloquent, and Inertia.'
        ]);

        $lessons = [
            ['title' => 'Intro & Setup', 'content' => 'Install, folders, env.', 'order' => 1],
            ['title' => 'Routing & Controllers', 'content' => 'Basics and resource routes.', 'order' => 2],
            ['title' => 'Eloquent Models', 'content' => 'Relationships and queries.', 'order' => 3],
            ['title' => 'Inertia Rendering', 'content' => 'Pages and props.', 'order' => 4],
        ];

        foreach ($lessons as $l) {
            Lesson::create(array_merge($l, ['course_id' => $course->id]));
        }

        $course2 = Course::create([
            'name' => 'React + Inertia',
            'description' => 'SPA experience with server-driven routing.'
        ]);

        foreach (range(1, 3) as $i) {
            Lesson::create([
                'course_id' => $course2->id,
                'title' => "Lesson $i",
                'content' => 'Hands-on practice.',
                'order' => $i
            ]);
        }
    }
}
