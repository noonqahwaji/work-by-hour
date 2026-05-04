<?php

namespace App\Http\Controllers\Api\Employer;

use App\Http\Controllers\Controller;
use App\Models\Applicant;
use App\Models\Job;
use App\Models\Interview;
use App\Events\NewApplicant;
use App\Events\ApplicationStatusChanged;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Validator;

class ApplicantController extends Controller
{
    public function index(Request $request)
    {
        $user = Auth::user();
        $employer = $user->employerProfile;
        
        if (!$employer) {
            return response()->json(['error' => 'Employer profile not found'], 404);
        }
        
        $jobId = $request->query('job_id');
        $status = $request->query('status');
        $search = $request->query('search');
        
        $applicants = Applicant::with(['job', 'user', 'interviews'])
            ->whereHas('job', function ($query) use ($employer) {
                $query->where('employer_id', $employer->id);
            })
            ->when($jobId, function ($query, $jobId) {
                return $query->where('job_id', $jobId);
            })
            ->when($status, function ($query, $status) {
                return $query->where('status', $status);
            })
            ->when($search, function ($query, $search) {
                return $query->where(function ($q) use ($search) {
                    $q->whereHas('user', function ($userQuery) use ($search) {
                        $userQuery->where('name', 'like', "%{$search}%")
                                 ->orWhere('email', 'like', "%{$search}%");
                    })
                    ->orWhereHas('job', function ($jobQuery) use ($search) {
                        $jobQuery->where('title', 'like', "%{$search}%");
                    });
                });
            })
            ->orderBy('created_at', 'desc')
            ->paginate($request->per_page ?? 15);
        
        return response()->json(['data' => $applicants]);
    }
    
    public function show($id)
    {
        $user = Auth::user();
        $employer = $user->employerProfile;
        
        $applicant = Applicant::with(['job', 'user.profile', 'interviews'])
            ->where('id', $id)
            ->whereHas('job', function ($query) use ($employer) {
                $query->where('employer_id', $employer->id);
            })
            ->firstOrFail();
        
        return response()->json(['data' => $applicant]);
    }
    
    public function updateStatus(Request $request, $id)
    {
        $validator = Validator::make($request->all(), [
            'status' => 'required|string|in:pending,reviewed,shortlisted,rejected,hired',
            'notes' => 'nullable|string',
        ]);
        
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }
        
        $user = Auth::user();
        $employer = $user->employerProfile;
        
        $applicant = Applicant::where('id', $id)
            ->whereHas('job', function ($query) use ($employer) {
                $query->where('employer_id', $employer->id);
            })
            ->firstOrFail();
        
        $oldStatus = $applicant->status;
        $applicant->status = $request->status;
        
        if ($request->status === 'reviewed') {
            $applicant->reviewed_at = now();
        }
        
        if ($request->has('notes')) {
            $applicant->notes = $request->notes;
        }
        
        $applicant->save();
        
        // Update job hired count if hired
        if ($request->status === 'hired') {
            $applicant->job->increment('hired_count');
        }
        
        // If moving from hired to another status, decrement hired count
        if ($oldStatus === 'hired' && $request->status !== 'hired') {
            $applicant->job->decrement('hired_count');
        }
        
        // Trigger status change event for notifications
        event(new ApplicationStatusChanged($applicant, $oldStatus, $request->status));
        
        return response()->json([
            'message' => 'Applicant status updated successfully',
            'data' => $applicant
        ]);
    }
    
    public function scheduleInterview(Request $request, $applicantId)
    {
        $validator = Validator::make($request->all(), [
            'type' => 'required|string|in:phone,video,in_person',
            'scheduled_at' => 'required|date|after:now',
            'duration_minutes' => 'required|integer|min:15|max:240',
            'notes' => 'nullable|string',
            'meeting_link' => 'nullable|string|url',
        ]);
        
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }
        
        $user = Auth::user();
        $employer = $user->employerProfile;
        
        $applicant = Applicant::where('id', $applicantId)
            ->whereHas('job', function ($query) use ($employer) {
                $query->where('employer_id', $employer->id);
            })
            ->firstOrFail();
        
        // Check if applicant is already hired
        if ($applicant->status === 'hired') {
            return response()->json([
                'error' => 'Cannot schedule interview for already hired applicant'
            ], 400);
        }
        
        // Create interview
        $interview = Interview::create([
            'applicant_id' => $applicantId,
            'type' => $request->type,
            'scheduled_at' => $request->scheduled_at,
            'duration_minutes' => $request->duration_minutes,
            'notes' => $request->notes,
            'meeting_link' => $request->meeting_link,
            'status' => 'scheduled',
        ]);
        
        // Update applicant status to shortlisted if not already
        if ($applicant->status !== 'shortlisted') {
            $applicant->status = 'shortlisted';
            $applicant->save();
        }
        
        // Trigger interview scheduled event for notifications
        event(new \App\Events\InterviewScheduled($interview));
        
        return response()->json([
            'message' => 'Interview scheduled successfully',
            'data' => $interview->load('applicant.user')
        ], 201);
    }
    
    public function bulkUpdateStatus(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'applicant_ids' => 'required|array',
            'applicant_ids.*' => 'exists:applicants,id',
            'status' => 'required|string|in:reviewed,shortlisted,rejected',
            'notes' => 'nullable|string',
        ]);
        
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }
        
        $user = Auth::user();
        $employer = $user->employerProfile;
        
        $updatedCount = Applicant::whereIn('id', $request->applicant_ids)
            ->whereHas('job', function ($query) use ($employer) {
                $query->where('employer_id', $employer->id);
            })
            ->update([
                'status' => $request->status,
                'notes' => $request->notes,
                'reviewed_at' => $request->status === 'reviewed' ? now() : null,
            ]);
        
        return response()->json([
            'message' => "Updated {$updatedCount} applicant(s) status",
            'updated_count' => $updatedCount
        ]);
    }
    
    public function getJobApplicants($jobId)
    {
        $user = Auth::user();
        $employer = $user->employerProfile;
        
        $job = Job::where('id', $jobId)
            ->where('employer_id', $employer->id)
            ->firstOrFail();
        
        $applicants = $job->applicants()
            ->with(['user', 'interviews'])
            ->orderBy('created_at', 'desc')
            ->paginate(15);
        
        return response()->json([
            'data' => $applicants,
            'job' => $job->only(['id', 'title', 'status'])
        ]);
    }
    
    public function getApplicantNotes($id)
    {
        $user = Auth::user();
        $employer = $user->employerProfile;
        
        $applicant = Applicant::where('id', $id)
            ->whereHas('job', function ($query) use ($employer) {
                $query->where('employer_id', $employer->id);
            })
            ->firstOrFail(['id', 'notes']);
        
        return response()->json(['data' => $applicant->notes]);
    }
    
    public function updateApplicantNotes(Request $request, $id)
    {
        $validator = Validator::make($request->all(), [
            'notes' => 'required|string|max:1000',
        ]);
        
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }
        
        $user = Auth::user();
        $employer = $user->employerProfile;
        
        $applicant = Applicant::where('id', $id)
            ->whereHas('job', function ($query) use ($employer) {
                $query->where('employer_id', $employer->id);
            })
            ->firstOrFail();
        
        $applicant->notes = $request->notes;
        $applicant->save();
        
        return response()->json([
            'message' => 'Notes updated successfully',
            'data' => $applicant->notes
        ]);
    }
    
    public function destroy($id)
    {
        $user = Auth::user();
        $employer = $user->employerProfile;
        
        $applicant = Applicant::where('id', $id)
            ->whereHas('job', function ($query) use ($employer) {
                $query->where('employer_id', $employer->id);
            })
            ->firstOrFail();
        
        // If applicant is hired, decrement hired count
        if ($applicant->status === 'hired') {
            $applicant->job->decrement('hired_count');
        }
        
        // Delete associated interviews first
        $applicant->interviews()->delete();
        
        // Delete applicant
        $applicant->delete();
        
        return response()->json(['message' => 'Applicant deleted successfully']);
    }
}