<?php

use App\Models\Course;
use Illuminate\Support\Facades\Route;
use Inertia\Inertia;

Route::get('/', function () {
    $courses = Course::with('lessons')->get()->map(function ($c) {
        return [
            'id' => $c->id,
            'name' => $c->name,
            'description' => $c->description,
            'lessons_count' => $c->lessons->count(),
        ];
    });

    return Inertia::render('courses/index', [
        'courses' => $courses,
    ]);
});

Route::get('/health', fn() => response('ok', 200));

