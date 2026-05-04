<?php

namespace App\Events;

use App\Models\Job;
use Illuminate\Broadcasting\Channel;
use Illuminate\Broadcasting\InteractsWithSockets;
use Illuminate\Broadcasting\PresenceChannel;
use Illuminate\Broadcasting\PrivateChannel;
use Illuminate\Contracts\Broadcasting\ShouldBroadcast;
use Illuminate\Foundation\Events\Dispatchable;
use Illuminate\Queue\SerializesModels;

class JobStatusChanged implements ShouldBroadcast
{
    use Dispatchable, InteractsWithSockets, SerializesModels;

    public $job;
    public $oldStatus;
    public $newStatus;
    public $userId;

    /**
     * Create a new event instance.
     */
    public function __construct(Job $job, string $oldStatus, string $newStatus)
    {
        $this->job = $job;
        $this->oldStatus = $oldStatus;
        $this->newStatus = $newStatus;
        $this->userId = $job->employer->user_id ?? null;
    }

    /**
     * Get the channels the event should broadcast on.
     *
     * @return array<int, \Illuminate\Broadcasting\Channel>
     */
    public function broadcastOn(): array
    {
        // Only broadcast to the specific employer who owns the job
        if ($this->userId) {
            return [
                new PrivateChannel('employer.jobs.' . $this->userId),
                new PrivateChannel('employer.notifications.' . $this->userId),
            ];
        }
        
        return [];
    }
    
    /**
     * The event's broadcast name.
     */
    public function broadcastAs(): string
    {
        return 'job.status.changed';
    }
    
    /**
     * Get the data to broadcast.
     */
    public function broadcastWith(): array
    {
        return [
            'job_id' => $this->job->id,
            'job_title' => $this->job->title,
            'old_status' => $this->oldStatus,
            'new_status' => $this->newStatus,
            'message' => $this->getMessage(),
            'timestamp' => now()->toISOString(),
            'type' => 'job_status_change',
        ];
    }
    
    /**
     * Get the notification message.
     */
    private function getMessage(): string
    {
        $action = $this->getAction();
        return "Job '{$this->job->title}' has been {$action}";
    }
    
    /**
     * Get the action description.
     */
    private function getAction(): string
    {
        $actions = [
            'draft' => 'saved as draft',
            'active' => 'published',
            'closed' => 'closed',
            'archived' => 'archived',
        ];
        
        return $actions[$this->newStatus] ?? 'updated';
    }
    
    /**
     * Determine if this event should broadcast.
     */
    public function broadcastWhen(): bool
    {
        // Only broadcast if status actually changed
        return $this->oldStatus !== $this->newStatus && $this->userId !== null;
    }
}