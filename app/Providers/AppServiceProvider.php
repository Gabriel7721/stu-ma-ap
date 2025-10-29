<?php

namespace App\Providers;

use Illuminate\Contracts\Foundation\Application;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /** @var \Illuminate\Foundation\Application|Application */
    protected $app;

    public function register(): void
    {
        if ($this->app->isLocal() && class_exists(\Laravel\Pail\PailServiceProvider::class)) {
            $this->app->register(\Laravel\Pail\PailServiceProvider::class);
        }
    }

    public function boot(): void
    {
        //
    }
}
