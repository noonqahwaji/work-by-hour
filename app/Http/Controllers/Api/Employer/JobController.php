<?php

namespace App\Http\Controllers\Api\Employer;

use App\Http\Controllers\Controller;
use App\Models\Job;
use App\Models\EmployerProfile;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Validator;

class JobController extends Controller
{
    public function index(Request $request)
    {
        $user = Auth::user();
        $employer = $user->employerProfile;
        
        $status = $request->query('status', 'active');
        $search = $request->query('search');
        
        $jobs = $employer->jobs()
            ->when($status, function ($query, $status) {
                return $query->where('status', $status);
            })
            ->when($search, function ($query, $search) {
                return $query->where(function ($q) use ($search) {
                    $q->where('title', 'like', "%{$search}%")
                      ->orWhere('description', 'like', "%{$search}%");
                });
            })
            ->orderBy('created_at', 'desc')
            ->paginate(10);

        return response()->json(['data' => $jobs]);
    }

    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'title' => 'required|string|max:255',
            'description' => 'required|string',
            'job_type' => 'required|string|in:full-time,part-time,contract,freelance,internship',
            'location' => 'required|string|max:255',
            'salary' => 'nullable|numeric',
            'experience_level' => 'nullable|string|in:entry,mid,senior',
            'requirements' => 'nullable|array',
            'benefits' => 'nullable|array',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $user = Auth::user();
        $employer = $user->employerProfile;

        $job = $employer->jobs()->create([
            'title' => $request->title,
            'description' => $request->description,
            'job_type' => $request->job_type,
            'location' => $request->location,
            'salary' => $request->salary,
            'experience_level' => $request->experience_level,
            'requirements' => $request->requirements ?? [],
            'benefits' => $request->benefits ?? [],
            'status' => 'active',
            'published_at' => now(),
        ]);

        return response()->json([
            'message' => 'Job posted successfully',
            'data' => $job
        ], 201);
    }

    public function show($id)
    {
        $user = Auth::user();
        $employer = $user->employerProfile;
        
        $job = $employer->jobs()->with(['applicants.user'])->findOrFail($id);
        
        return response()->json(['data' => $job]);
    }

    public function update(Request $request, $id)
    {
        $validator = Validator::make($request->all(), [
            'title' => 'sometimes|required|string|max:255',
            'description' => 'sometimes|required|string',
            'job_type' => 'sometimes|required|string|in:full-time,part-time,contract,freelance,internship',
            'location' => 'sometimes|required|string|max:255',
            'salary' => 'nullable|numeric',
            'status' => 'sometimes|required|string|in:active,closed,draft',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $user = Auth::user();
        $employer = $user->employerProfile;
        
        $job = $employer->jobs()->findOrFail($id);
        
        if ($request->has('status') && $request->status == 'closed') {
            $request->merge(['closed_at' => now()]);
        }
        
        $job->update($request->all());

        return response()->json([
            'message' => 'Job updated successfully',
            'data' => $job
        ]);
    }

    public function destroy($id)
    {
        $user = Auth::user();
        $employer = $user->employerProfile;
        
        $job = $employer->jobs()->findOrFail($id);
        $job->delete();

        return response()->json(['message' => 'Job deleted successfully']);
    }
}