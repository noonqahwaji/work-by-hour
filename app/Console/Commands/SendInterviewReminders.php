<?php
namespace App\Console\Commands;

use App\Models\Interview;
use App\Notifications\InterviewReminderNotification;
use Illuminate\Console\Command;

class SendInterviewReminders extends Command
{
    protected $signature = 'notifications:send-interview-reminders';
    protected $description = 'Send interview reminder notifications';

    public function handle()
    {
        $interviews = Interview::where('status', 'scheduled')
            ->where('scheduled_at', '>', now())
            ->where('scheduled_at', '<=', now()->addHour())
            ->with(['applicant.job.employer.user'])
            ->get();

        foreach ($interviews as $interview) {
            $employer = $interview->applicant->job->employer->user;
            $employer->notify(new InterviewReminderNotification($interview));
            
            $this->info("Sent reminder for interview ID: {$interview->id}");
        }

        $this->info("Sent {$interviews->count()} interview reminders");
    }
}