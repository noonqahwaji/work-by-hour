<?php

namespace App\Http\Controllers\Api\Employer;

use App\Http\Controllers\Controller;
use App\Models\Interview;
use App\Models\Applicant;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Validator;
use Carbon\Carbon;

class InterviewController extends Controller
{
    public function index(Request $request)
    {
        $user = Auth::user();
        $employer = $user->employerProfile;
        
        $status = $request->query('status', 'scheduled');
        $dateFrom = $request->query('date_from');
        $dateTo = $request->query('date_to');
        
        $interviews = Interview::with(['applicant.job', 'applicant.user'])
            ->whereHas('applicant.job', function ($query) use ($employer) {
                $query->where('employer_id', $employer->id);
            })
            ->when($status, function ($query, $status) {
                return $query->where('status', $status);
            })
            ->when($dateFrom, function ($query, $dateFrom) {
                return $query->whereDate('scheduled_at', '>=', $dateFrom);
            })
            ->when($dateTo, function ($query, $dateTo) {
                return $query->whereDate('scheduled_at', '<=', $dateTo);
            })
            ->orderBy('scheduled_at', 'asc')
            ->paginate($request->per_page ?? 15);
        
        // Group interviews by date for calendar view
        $groupedInterviews = $interviews->groupBy(function ($interview) {
            return Carbon::parse($interview->scheduled_at)->format('Y-m-d');
        });
        
        return response()->json([
            'data' => $interviews,
            'grouped_by_date' => $groupedInterviews,
            'meta' => [
                'total' => $interviews->total(),
                'scheduled_count' => Interview::whereHas('applicant.job', function ($query) use ($employer) {
                    $query->where('employer_id', $employer->id);
                })->where('status', 'scheduled')->count(),
                'completed_count' => Interview::whereHas('applicant.job', function ($query) use ($employer) {
                    $query->where('employer_id', $employer->id);
                })->where('status', 'completed')->count(),
            ]
        ]);
    }
    
    public function show($id)
    {
        $user = Auth::user();
        $employer = $user->employerProfile;
        
        $interview = Interview::with([
            'applicant.job',
            'applicant.user.profile',
            'applicant.interviews' => function ($query) use ($id) {
                $query->where('id', '!=', $id)->orderBy('scheduled_at', 'desc');
            }
        ])
        ->where('id', $id)
        ->whereHas('applicant.job', function ($query) use ($employer) {
            $query->where('employer_id', $employer->id);
        })
        ->firstOrFail();
        
        return response()->json(['data' => $interview]);
    }
    
    public function update(Request $request, $id)
    {
        $validator = Validator::make($request->all(), [
            'type' => 'sometimes|required|string|in:phone,video,in_person',
            'scheduled_at' => 'sometimes|required|date|after:now',
            'duration_minutes' => 'sometimes|required|integer|min:15|max:240',
            'notes' => 'nullable|string',
            'meeting_link' => 'nullable|string|url',
            'status' => 'sometimes|required|string|in:scheduled,completed,cancelled,rescheduled',
        ]);
        
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }
        
        $user = Auth::user();
        $employer = $user->employerProfile;
        
        $interview = Interview::where('id', $id)
            ->whereHas('applicant.job', function ($query) use ($employer) {
                $query->where('employer_id', $employer->id);
            })
            ->firstOrFail();
        
        $oldStatus = $interview->status;
        $interview->update($request->all());
        
        // If interview is completed, add feedback
        if ($request->status === 'completed' && $request->has('feedback')) {
            $interview->feedback = $request->feedback;
            $interview->save();
        }
        
        // If interview is cancelled, notify applicant
        if ($request->status === 'cancelled') {
            // You can trigger a cancellation notification event here
        }
        
        return response()->json([
            'message' => 'Interview updated successfully',
            'data' => $interview->fresh()
        ]);
    }
    
    public function updateStatus(Request $request, $id)
    {
        $validator = Validator::make($request->all(), [
            'status' => 'required|string|in:scheduled,completed,cancelled,rescheduled',
            'feedback' => 'nullable|array',
            'cancellation_reason' => 'nullable|string|required_if:status,cancelled',
        ]);
        
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }
        
        $user = Auth::user();
        $employer = $user->employerProfile;
        
        $interview = Interview::where('id', $id)
            ->whereHas('applicant.job', function ($query) use ($employer) {
                $query->where('employer_id', $employer->id);
            })
            ->firstOrFail();
        
        $oldStatus = $interview->status;
        $interview->status = $request->status;
        
        // Add feedback if interview is completed
        if ($request->status === 'completed' && $request->has('feedback')) {
            $interview->feedback = $request->feedback;
        }
        
        // Add cancellation reason if cancelled
        if ($request->status === 'cancelled' && $request->has('cancellation_reason')) {
            $interview->notes = $interview->notes . "\n\nCancellation Reason: " . $request->cancellation_reason;
        }
        
        $interview->save();
        
        // If interview completed and feedback suggests hiring, update applicant status
        if ($request->status === 'completed' && isset($request->feedback['recommendation']) && $request->feedback['recommendation'] === 'hire') {
            $applicant = $interview->applicant;
            $applicant->status = 'hired';
            $applicant->save();
            
            // Update job hired count
            $applicant->job->increment('hired_count');
        }
        
        return response()->json([
            'message' => 'Interview status updated successfully',
            'data' => $interview->fresh()->load('applicant')
        ]);
    }
    
    public function addFeedback(Request $request, $id)
    {
        $validator = Validator::make($request->all(), [
            'feedback' => 'required|array',
            'feedback.rating' => 'required|integer|min:1|max:5',
            'feedback.strengths' => 'nullable|array',
            'feedback.weaknesses' => 'nullable|array',
            'feedback.recommendation' => 'required|string|in:hire,reject,second_interview',
            'feedback.notes' => 'nullable|string',
        ]);
        
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }
        
        $user = Auth::user();
        $employer = $user->employerProfile;
        
        $interview = Interview::where('id', $id)
            ->whereHas('applicant.job', function ($query) use ($employer) {
                $query->where('employer_id', $employer->id);
            })
            ->firstOrFail();
        
        $interview->feedback = $request->feedback;
        $interview->status = 'completed';
        $interview->save();
        
        // Update applicant status based on recommendation
        $applicant = $interview->applicant;
        $recommendation = $request->feedback['recommendation'];
        
        if ($recommendation === 'hire') {
            $applicant->status = 'hired';
            $applicant->job->increment('hired_count');
        } elseif ($recommendation === 'reject') {
            $applicant->status = 'rejected';
        }
        
        $applicant->save();
        
        return response()->json([
            'message' => 'Feedback added successfully',
            'data' => $interview
        ]);
    }
    
    public function getTodayInterviews()
    {
        $user = Auth::user();
        $employer = $user->employerProfile;
        
        $today = now()->format('Y-m-d');
        
        $interviews = Interview::with(['applicant.job', 'applicant.user'])
            ->whereHas('applicant.job', function ($query) use ($employer) {
                $query->where('employer_id', $employer->id);
            })
            ->whereDate('scheduled_at', $today)
            ->where('status', 'scheduled')
            ->orderBy('scheduled_at', 'asc')
            ->get();
        
        $upcoming = Interview::with(['applicant.job', 'applicant.user'])
            ->whereHas('applicant.job', function ($query) use ($employer) {
                $query->where('employer_id', $employer->id);
            })
            ->where('scheduled_at', '>', now())
            ->where('status', 'scheduled')
            ->orderBy('scheduled_at', 'asc')
            ->limit(5)
            ->get();
        
        return response()->json([
            'data' => [
                'today' => $interviews,
                'upcoming' => $upcoming,
                'today_count' => $interviews->count(),
                'upcoming_count' => $upcoming->count(),
            ]
        ]);
    }
    
    public function getCalendarInterviews(Request $request)
    {
        $user = Auth::user();
        $employer = $user->employerProfile;
        
        $month = $request->query('month', now()->month);
        $year = $request->query('year', now()->year);
        
        $interviews = Interview::with(['applicant.job', 'applicant.user'])
            ->whereHas('applicant.job', function ($query) use ($employer) {
                $query->where('employer_id', $employer->id);
            })
            ->whereMonth('scheduled_at', $month)
            ->whereYear('scheduled_at', $year)
            ->where('status', 'scheduled')
            ->orderBy('scheduled_at', 'asc')
            ->get()
            ->groupBy(function ($interview) {
                return Carbon::parse($interview->scheduled_at)->format('Y-m-d');
            });
        
        // Create calendar structure
        $calendar = [];
        $daysInMonth = Carbon::create($year, $month, 1)->daysInMonth;
        
        for ($day = 1; $day <= $daysInMonth; $day++) {
            $date = Carbon::create($year, $month, $day)->format('Y-m-d');
            $calendar[$date] = [
                'date' => $date,
                'interviews' => $interviews[$date] ?? [],
                'count' => isset($interviews[$date]) ? $interviews[$date]->count() : 0,
            ];
        }
        
        return response()->json([
            'data' => $calendar,
            'meta' => [
                'month' => $month,
                'year' => $year,
                'total_interviews' => array_sum(array_column($calendar, 'count')),
            ]
        ]);
    }
    
    public function reschedule(Request $request, $id)
    {
        $validator = Validator::make($request->all(), [
            'new_date' => 'required|date|after:now',
            'reason' => 'nullable|string',
        ]);
        
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }
        
        $user = Auth::user();
        $employer = $user->employerProfile;
        
        $interview = Interview::where('id', $id)
            ->whereHas('applicant.job', function ($query) use ($employer) {
                $query->where('employer_id', $employer->id);
            })
            ->firstOrFail();
        
        // Create a record of the reschedule
        $oldDate = $interview->scheduled_at;
        
        $interview->scheduled_at = $request->new_date;
        $interview->status = 'rescheduled';
        
        if ($request->has('reason')) {
            $interview->notes = $interview->notes . "\n\nRescheduled from {$oldDate} to {$request->new_date}. Reason: {$request->reason}";
        }
        
        $interview->save();
        
        // Create a new scheduled interview
        $newInterview = Interview::create([
            'applicant_id' => $interview->applicant_id,
            'type' => $interview->type,
            'scheduled_at' => $request->new_date,
            'duration_minutes' => $interview->duration_minutes,
            'notes' => $interview->notes,
            'meeting_link' => $interview->meeting_link,
            'status' => 'scheduled',
        ]);
        
        return response()->json([
            'message' => 'Interview rescheduled successfully',
            'data' => [
                'old_interview' => $interview,
                'new_interview' => $newInterview,
            ]
        ]);
    }
    
    public function destroy($id)
    {
        $user = Auth::user();
        $employer = $user->employerProfile;
        
        $interview = Interview::where('id', $id)
            ->whereHas('applicant.job', function ($query) use ($employer) {
                $query->where('employer_id', $employer->id);
            })
            ->firstOrFail();
        
        $interview->delete();
        
        return response()->json(['message' => 'Interview deleted successfully']);
    }
}