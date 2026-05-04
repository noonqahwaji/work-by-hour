<?php

namespace App\Providers;

use Illuminate\Auth\Events\Registered;
use Illuminate\Auth\Listeners\SendEmailVerificationNotification;
use Illuminate\Foundation\Support\Providers\EventServiceProvider as ServiceProvider;
use Illuminate\Support\Facades\Event;

class EventServiceProvider extends ServiceProvider
{
    /**
     * The event to listener mappings for the application.
     *
     * @var array<class-string, array<int, class-string>>
     */
    protected $listen = [
        Registered::class => [
            SendEmailVerificationNotification::class,
        ],
        
        // Custom events for employer notifications
        \App\Events\NewApplicant::class => [
            \App\Listeners\SendNewApplicantNotification::class,
        ],
        
        \App\Events\InterviewScheduled::class => [
            \App\Listeners\SendInterviewScheduledNotification::class,
        ],
        
        \App\Events\ApplicationStatusChanged::class => [
            \App\Listeners\SendApplicationStatusNotification::class,
        ],
        
        \App\Events\JobStatusChanged::class => [
            \App\Listeners\SendJobStatusNotification::class,
        ],
    ];

    /**
     * Register any events for your application.
     */
    public function boot(): void
    {
        //
    }

    /**
     * Determine if events and listeners should be automatically discovered.
     */
    public function shouldDiscoverEvents(): bool
    {
        return false;
    }
}