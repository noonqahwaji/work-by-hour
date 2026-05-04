<?php

namespace App\Listeners;

use App\Events\ApplicationStatusChanged;
use App\Notifications\ApplicationStatusNotification;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Queue\InteractsWithQueue;

class SendApplicationStatusNotification implements ShouldQueue
{
    use InteractsWithQueue;

    /**
     * Handle the event.
     */
    public function handle(ApplicationStatusChanged $event): void
    {
        $applicant = $event->applicant;
        $job = $applicant->job;
        $employer = $job->employer->user;
        $jobSeeker = $applicant->user;
        
        // 1. Send notification to employer (if needed)
        if ($employer && $this->shouldNotifyEmployer($event->newStatus)) {
            $this->sendEmployerNotification($employer, $applicant, $event);
        }
        
        // 2. Send notification to job seeker (applicant)
        if ($jobSeeker) {
            $this->sendJobSeekerNotification($jobSeeker, $applicant, $event);
        }
        
        // 3. Update job statistics if hired
        if ($event->newStatus === 'hired') {
            $job->increment('hired_count');
            
            // Auto-close job if hiring quota is reached (optional)
            $this->checkAndCloseJobIfComplete($job);
        }
        
        // 4. If moving from hired to another status, decrement count
        if ($event->oldStatus === 'hired' && $event->newStatus !== 'hired') {
            $job->decrement('hired_count');
        }
    }
    
    /**
     * Check if employer should be notified for this status change.
     */
    private function shouldNotifyEmployer(string $status): bool
    {
        // Notify employer for important status changes
        $importantStatuses = ['shortlisted', 'hired', 'rejected'];
        return in_array($status, $importantStatuses);
    }
    
    /**
     * Send notification to employer.
     */
    private function sendEmployerNotification($employer, $applicant, $event): void
    {
        $notificationData = [
            'applicant_id' => $applicant->id,
            'applicant_name' => $applicant->user->name,
            'job_title' => $applicant->job->title,
            'job_id' => $applicant->job_id,
            'old_status' => $event->oldStatus,
            'new_status' => $event->newStatus,
            'type' => 'application_status_change',
        ];
        
        // Check employer's notification preferences
        $preference = $employer->notificationPreferences()
            ->where('type', 'application_status')
            ->first();
            
        if ($preference && $preference->in_app) {
            $employer->notify(new \App\Notifications\ApplicationStatusNotification(
                $applicant,
                $event->oldStatus,
                $event->newStatus,
                'employer'
            ));
        }
    }
    
    /**
     * Send notification to job seeker.
     */
    private function sendJobSeekerNotification($jobSeeker, $applicant, $event): void
    {
        // Job seekers should always know about their application status
        $notificationData = [
            'applicant_id' => $applicant->id,
            'job_title' => $applicant->job->title,
            'company_name' => $applicant->job->employer->company_name,
            'old_status' => $event->oldStatus,
            'new_status' => $event->newStatus,
            'type' => 'application_status_update',
        ];
        
        // You can create a separate notification for job seekers
        // $jobSeeker->notify(new JobSeekerApplicationStatusNotification(
        //     $applicant,
        //     $event->oldStatus,
        //     $event->newStatus
        // ));
        
        // For now, we'll just log it or use a generic notification
        if ($jobSeeker->fcm_token) {
            $this->sendPushNotification($jobSeeker, $applicant, $event);
        }
    }
    
    /**
     * Send push notification to job seeker.
     */
    private function sendPushNotification($jobSeeker, $applicant, $event): void
    {
        $message = $this->getJobSeekerMessage($applicant, $event);
        
        // This is a placeholder - implement with your push notification service
        // Example using Firebase Cloud Messaging:
        /*
        $fcm = new \App\Services\FCMService();
        $fcm->send(
            $jobSeeker->fcm_token,
            'Application Status Update',
            $message,
            [
                'applicant_id' => $applicant->id,
                'job_id' => $applicant->job_id,
                'status' => $event->newStatus,
            ]
        );
        */
    }
    
    /**
     * Get message for job seeker.
     */
    private function getJobSeekerMessage($applicant, $event): string
    {
        $messages = [
            'shortlisted' => "Congratulations! Your application for '{$applicant->job->title}' has been shortlisted.",
            'hired' => "🎉 Great news! You've been hired for '{$applicant->job->title}'!",
            'rejected' => "Your application for '{$applicant->job->title}' has been reviewed.",
            'reviewed' => "Your application for '{$applicant->job->title}' has been reviewed by the employer.",
        ];
        
        return $messages[$event->newStatus] ?? 
               "Your application status for '{$applicant->job->title}' has been updated to {$event->newStatus}.";
    }
    
    /**
     * Check and close job if hiring quota is reached.
     */
    private function checkAndCloseJobIfComplete($job): void
    {
        // Example: Close job if we've hired the required number
        // You can customize this logic based on your requirements
        $targetHires = 1; // Or get from job settings
        $currentHires = $job->hired_count;
        
        if ($currentHires >= $targetHires) {
            $oldStatus = $job->status;
            $job->update(['status' => 'closed', 'closed_at' => now()]);
            
            // Trigger job status changed event
            event(new \App\Events\JobStatusChanged($job, $oldStatus, 'closed'));
        }
    }
}