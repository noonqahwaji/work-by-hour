<?php

namespace App\Listeners;

use App\Events\JobStatusChanged;
use App\Notifications\JobStatusNotification;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Queue\InteractsWithQueue;

class SendJobStatusNotification implements ShouldQueue
{
    use InteractsWithQueue;

    /**
     * Handle the event.
     */
    public function handle(JobStatusChanged $event): void
    {
        $job = $event->job;
        $employer = $job->employer->user;
        
        // 1. Send notification to employer
        if ($employer) {
            $this->sendEmployerNotification($employer, $job, $event);
        }
        
        // 2. Handle specific status changes
        switch ($event->newStatus) {
            case 'active':
                $this->handleJobPublished($job);
                break;
                
            case 'closed':
                $this->handleJobClosed($job);
                break;
                
            case 'draft':
                $this->handleJobSavedAsDraft($job);
                break;
        }
    }
    
    /**
     * Send notification to employer.
     */
    private function sendEmployerNotification($employer, $job, $event): void
    {
        // Check employer's notification preferences
        $preference = $employer->notificationPreferences()
            ->where('type', 'job_status_change')
            ->first();
            
        if ($preference && $preference->in_app) {
            $employer->notify(new JobStatusNotification(
                $job,
                $event->oldStatus,
                $event->newStatus
            ));
        }
        
        // Also send email if enabled
        if ($preference && $preference->email) {
            $this->sendEmailNotification($employer, $job, $event);
        }
    }
    
    /**
     * Send email notification.
     */
    private function sendEmailNotification($employer, $job, $event): void
    {
        $subject = "Job Status Updated: {$job->title}";
        $action = $this->getActionText($event->newStatus);
        
        $data = [
            'employer_name' => $employer->name,
            'job_title' => $job->title,
            'old_status' => $event->oldStatus,
            'new_status' => $event->newStatus,
            'action' => $action,
            'job_url' => url("/employer/jobs/{$job->id}"),
        ];
        
        // Send email using Laravel Mail
        \Illuminate\Support\Facades\Mail::to($employer->email)
            ->send(new \App\Mail\JobStatusUpdatedMail($data));
    }
    
    /**
     * Handle job published event.
     */
    private function handleJobPublished($job): void
    {
        // 1. Notify relevant job seekers (optional)
        $this->notifyRelevantJobSeekers($job);
        
        // 2. Update published_at timestamp if not set
        if (!$job->published_at) {
            $job->update(['published_at' => now()]);
        }
        
        // 3. Increment job posting count for employer
        $employer = $job->employer;
        // You can track stats here if needed
        
        // 4. Log the publication
        \App\Models\ActivityLog::create([
            'user_id' => $employer->user_id,
            'action' => 'job_published',
            'description' => "Job '{$job->title}' published",
            'related_id' => $job->id,
            'related_type' => Job::class,
        ]);
    }
    
    /**
     * Handle job closed event.
     */
    private function handleJobClosed($job): void
    {
        // 1. Notify all applicants about job closure
        $this->notifyApplicantsJobClosed($job);
        
        // 2. Update closed_at timestamp if not set
        if (!$job->closed_at) {
            $job->update(['closed_at' => now()]);
        }
        
        // 3. Auto-reject pending applications (optional)
        $this->autoRejectPendingApplications($job);
        
        // 4. Log the closure
        \App\Models\ActivityLog::create([
            'user_id' => $job->employer->user_id,
            'action' => 'job_closed',
            'description' => "Job '{$job->title}' closed",
            'related_id' => $job->id,
            'related_type' => Job::class,
        ]);
    }
    
    /**
     * Handle job saved as draft.
     */
    private function handleJobSavedAsDraft($job): void
    {
        // Log the save as draft action
        \App\Models\ActivityLog::create([
            'user_id' => $job->employer->user_id,
            'action' => 'job_saved_draft',
            'description' => "Job '{$job->title}' saved as draft",
            'related_id' => $job->id,
            'related_type' => Job::class,
        ]);
    }
    
    /**
     * Notify relevant job seekers about new job.
     */
    private function notifyRelevantJobSeekers($job): void
    {
        // Find job seekers who match job criteria
        // This is a simplified example - customize based on your needs
        
        /*
        $relevantJobSeekers = \App\Models\User::where('user_type', 'worker')
            ->whereHas('profile', function ($query) use ($job) {
                // Match by location
                $query->where('location', 'like', '%' . $job->location . '%')
                      // Match by skills (if you have skills table)
                      ->orWhereHas('skills', function ($skillQuery) use ($job) {
                          $skillQuery->whereIn('skill_id', $job->required_skills ?? []);
                      });
            })
            ->whereDoesntHave('applications', function ($query) use ($job) {
                $query->where('job_id', $job->id);
            })
            ->limit(50) // Limit to avoid spamming
            ->get();
        
        foreach ($relevantJobSeekers as $jobSeeker) {
            // Send notification to job seeker
            $jobSeeker->notify(new \App\Notifications\NewJobNotification($job));
        }
        */
    }
    
    /**
     * Notify applicants when job is closed.
     */
    private function notifyApplicantsJobClosed($job): void
    {
        $applicants = $job->applicants()
            ->with('user')
            ->whereIn('status', ['pending', 'reviewed', 'shortlisted'])
            ->get();
        
        foreach ($applicants as $applicant) {
            // Create a notification for each applicant
            $applicant->user->notify(new \App\Notifications\JobClosedNotification(
                $job,
                $applicant
            ));
        }
    }
    
    /**
     * Auto-reject pending applications when job is closed.
     */
    private function autoRejectPendingApplications($job): void
    {
        $job->applicants()
            ->whereIn('status', ['pending', 'reviewed'])
            ->update([
                'status' => 'rejected',
                'notes' => \DB::raw("CONCAT(COALESCE(notes, ''), '\n\nAutomatically rejected because job was closed.')")
            ]);
    }
    
    /**
     * Get action text for notification.
     */
    private function getActionText(string $status): string
    {
        $actions = [
            'draft' => 'saved as draft',
            'active' => 'published',
            'closed' => 'closed',
            'archived' => 'archived',
        ];
        
        return $actions[$status] ?? 'updated';
    }
}