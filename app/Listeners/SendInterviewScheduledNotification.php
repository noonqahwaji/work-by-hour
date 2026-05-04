<?php

namespace App\Listeners;

use App\Events\InterviewScheduled;
use App\Notifications\InterviewScheduledNotification;
use App\Notifications\InterviewReminderNotification;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Queue\InteractsWithQueue;
use Illuminate\Support\Facades\Queue;

class SendInterviewScheduledNotification implements ShouldQueue
{
    public function handle(InterviewScheduled $event)
    {
        $interview = $event->interview;
        $applicant = $interview->applicant;
        $job = $applicant->job;
        $employer = $job->employer->user;
        
        // Send immediate notification
        if ($job->notify_on_interview) {
            $employer->notify(new InterviewScheduledNotification($interview));
        }
        
        // Schedule reminder notification (1 hour before)
        $reminderTime = $interview->scheduled_at->subHour();
        if ($reminderTime > now()) {
            Queue::later($reminderTime, function () use ($interview, $employer) {
                $employer->notify(new InterviewReminderNotification($interview));
            });
        }
    }
}