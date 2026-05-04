<?php

namespace App\Http\Controllers\Api\Employer;

use App\Http\Controllers\Controller;
use App\Models\EmployerProfile;
use App\Models\Job;
use App\Models\Applicant;
use App\Models\Interview;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class DashboardController extends Controller
{
public function getOverview()
{
    $user = Auth::user();

    if (!$user || $user->user_type !== 'employer') {
        return response()->json(['error' => 'Unauthorized'], 403);
    }

    $jobIds = $user->jobs()->pluck('id');

    $activeJobs = $user->jobs()->where('status', 'active')->count();

    $totalApplicants = Applicant::whereIn('job_id', $jobIds)->count();

    $interviewsCount = Interview::whereHas('applicant', function ($query) use ($jobIds) {
        $query->whereIn('job_id', $jobIds);
    })->where('status', 'scheduled')->count();

    $hiredCount = Applicant::whereIn('job_id', $jobIds)
        ->where('status', 'hired')
        ->count();

    return response()->json([
        'data' => [
            'active_jobs' => $activeJobs,
            'applicants' => $totalApplicants,
            'interviews' => $interviewsCount,
            'hired' => $hiredCount,
        ]
    ]);
}


public function getRecentActivity()
{
    $user = Auth::user();

    if (!$user || $user->user_type !== 'employer') {
        return response()->json(['error' => 'Unauthorized'], 403);
    }

    $jobIds = $user->jobs()->pluck('id');

    // 1. Recent Applicants
    $recentApplicants = Applicant::with(['job', 'user'])
        ->whereIn('job_id', $jobIds)
        ->latest()
        ->limit(10)
        ->get()
        ->map(function ($applicant) {
            return [
                'type' => 'new_applicant',
                'title' => "New applicant for \"{$applicant->job->title}\"",
                'time' => $applicant->created_at->diffForHumans(),
                'data' => [
                    'job_id' => $applicant->job_id,
                    'applicant_id' => $applicant->id,
                    'user_name' => $applicant->user->name,
                ]
            ];
        });

    // 2. Recent Interviews
    $recentInterviews = Interview::with(['applicant.user', 'applicant.job'])
        ->whereHas('applicant', function ($query) use ($jobIds) {
            $query->whereIn('job_id', $jobIds);
        })
        ->latest('scheduled_at')
        ->limit(10)
        ->get()
        ->map(function ($interview) {
            return [
                'type' => 'interview_scheduled',
                'title' => "Interview scheduled with {$interview->applicant->user->name}",
                'time' => $interview->created_at->diffForHumans(),
                'data' => [
                    'interview_id' => $interview->id,
                    'applicant_name' => $interview->applicant->user->name,
                    'scheduled_at' => $interview->scheduled_at,
                ]
            ];
        });

    // 3. Recent Jobs
    $recentJobs = $user->jobs()
        ->latest()
        ->limit(10)
        ->get()
        ->map(function ($job) {
            return [
                'type' => $job->status === 'active' ? 'job_published' : 'job_closed',
                'title' => $job->status === 'active'
                    ? "Job post \"{$job->title}\" published"
                    : "Position \"{$job->title}\" closed",
                'time' => $job->created_at->diffForHumans(),
                'data' => [
                    'job_id' => $job->id,
                    'job_title' => $job->title,
                    'status' => $job->status,
                ]
            ];
        });

    $activities = collect()
        ->merge($recentApplicants)
        ->merge($recentInterviews)
        ->merge($recentJobs)
        ->sortByDesc(fn ($item) => now()->sub($item['time'])) // optional, or remove sorting
        ->values()
        ->take(10);

    return response()->json(['data' => $activities]);
}


    public function getTips()
    {
        $tips = [
            [
                'title' => 'Write clear job descriptions',
                'description' => 'Clear descriptions attract better candidates',
            ],
            [
                'title' => 'Respond quickly to applicants',
                'description' => 'Fast responses improve candidate experience',
            ],
            [
                'title' => 'Use screening questions',
                'description' => 'Save time by filtering candidates early',
            ],
            [
                'title' => 'Set realistic salary ranges',
                'description' => 'Competitive salaries attract quality candidates',
            ],
            [
                'title' => 'Conduct structured interviews',
                'description' => 'Consistent questions lead to fair comparisons',
            ],
        ];

        return response()->json(['data' => $tips]);
    }
}