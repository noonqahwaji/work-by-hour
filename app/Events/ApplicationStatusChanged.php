<?php

// app/Events/ApplicationStatusChanged.php
namespace App\Events;

use App\Models\Applicant;
use Illuminate\Foundation\Events\Dispatchable;
use Illuminate\Queue\SerializesModels;

class ApplicationStatusChanged
{
    use Dispatchable, SerializesModels;

    public $applicant;
    public $oldStatus;
    public $newStatus;

    public function __construct(Applicant $applicant, $oldStatus, $newStatus)
    {
        $this->applicant = $applicant;
        $this->oldStatus = $oldStatus;
        $this->newStatus = $newStatus;
    }
}