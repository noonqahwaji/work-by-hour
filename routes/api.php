<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\Employer\EmployerController;
use App\Http\Controllers\Api\Employer\DashboardController;
use App\Http\Controllers\Api\Employer\JobPostController;
use App\Http\Controllers\Api\Employer\ApplicationController;
use App\Http\Controllers\Api\Employer\ApplicantController;
use App\Http\Controllers\Api\Employer\InterviewController;
use App\Http\Controllers\Api\Employer\NotificationController;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
|
| Here is where you can register API routes for your application. These
| routes are loaded by the RouteServiceProvider and all of them will
| be assigned to the "api" middleware group. Make something great!
|
*/

// Public routes
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);
Route::post('/forgot-password', [AuthController::class, 'forgotPassword']);
Route::post('/check-availability', [AuthController::class, 'checkAvailability']); // Optional
Route::get('/health', [AuthController::class, 'health']); // Health check

// Protected routes (require authentication)
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/user', [AuthController::class, 'user']);
    
    // Employer routes
    Route::prefix('employer')->group(function () {
        
        // Dashboard routes
        Route::prefix('dashboard')->group(function () {
            Route::get('/overview', [DashboardController::class, 'getOverview']);
            Route::get('/recent-activity', [DashboardController::class, 'getRecentActivity']);
            Route::put('/activity/{id}/read', [DashboardController::class, 'markActivityAsRead']);
            Route::put('/activity/read-all', [DashboardController::class, 'markAllActivitiesAsRead']);
            Route::get('/data', [EmployerController::class, 'getDashboardData']);
            Route::get('/stats', [DashboardController::class, 'getOverviewStats']); // New route
            Route::get('/tips', [DashboardController::class, 'getTips']); // New route
        });
        
        // Profile routes
        Route::prefix('profile')->group(function () {
            Route::get('/', [EmployerController::class, 'getProfile']);
            Route::put('/', [EmployerController::class, 'updateProfile']);
        });
        
        // Job posts routes
        Route::prefix('jobs')->group(function () {
            Route::get('/', [JobPostController::class, 'index']);
            Route::post('/', [JobPostController::class, 'store']);
            Route::get('/{id}', [JobPostController::class, 'show']);
            Route::put('/{id}', [JobPostController::class, 'update']);
            Route::delete('/{id}', [JobPostController::class, 'destroy']);
            Route::get('/{id}/stats', [JobPostController::class, 'getStats']);
            
            // Job applications (using JobPostController)
            Route::get('/{id}/applications', [ApplicationController::class, 'getJobApplications']);
        });
        
        // Applications routes (legacy - kept for backward compatibility)
        Route::prefix('applications')->group(function () {
            Route::get('/', [ApplicationController::class, 'index']);
            Route::get('/{id}', [ApplicationController::class, 'show']);
            Route::put('/{id}/status', [ApplicationController::class, 'updateStatus']);
        });
        
        // New Applicant Routes (more comprehensive)
        Route::prefix('applicants')->group(function () {
            Route::get('/', [ApplicantController::class, 'index']);
            Route::get('/{id}', [ApplicantController::class, 'show']);
            Route::put('/{id}/status', [ApplicantController::class, 'updateStatus']);
            Route::post('/{id}/interview', [ApplicantController::class, 'scheduleInterview']);
            Route::post('/bulk-update', [ApplicantController::class, 'bulkUpdateStatus']);
            Route::get('/{id}/notes', [ApplicantController::class, 'getApplicantNotes']);
            Route::put('/{id}/notes', [ApplicantController::class, 'updateApplicantNotes']);
            Route::delete('/{id}', [ApplicantController::class, 'destroy']);
            Route::get('/job/{jobId}', [ApplicantController::class, 'getJobApplicants']);
        });
        
        // Interview Routes
        Route::prefix('interviews')->group(function () {
            Route::get('/', [InterviewController::class, 'index']);
            Route::get('/{id}', [InterviewController::class, 'show']);
            Route::put('/{id}', [InterviewController::class, 'update']);
            Route::put('/{id}/status', [InterviewController::class, 'updateStatus']);
            Route::post('/{id}/feedback', [InterviewController::class, 'addFeedback']);
            Route::post('/{id}/reschedule', [InterviewController::class, 'reschedule']);
            Route::delete('/{id}', [InterviewController::class, 'destroy']);
            Route::get('/today', [InterviewController::class, 'getTodayInterviews']);
            Route::get('/calendar', [InterviewController::class, 'getCalendarInterviews']);
        });
        
        // Notification Routes
        Route::prefix('notifications')->group(function () {
            Route::get('/', [NotificationController::class, 'index']);
            Route::get('/unread-count', [NotificationController::class, 'getUnreadCount']);
            Route::get('/preferences', [NotificationController::class, 'getPreferences']);
            Route::put('/preferences', [NotificationController::class, 'updatePreferences']);
            Route::post('/mark-all-read', [NotificationController::class, 'markAllAsRead']);
            Route::post('/clear-all', [NotificationController::class, 'clearAll']);
            Route::put('/{id}/read', [NotificationController::class, 'markAsRead']);
            Route::delete('/{id}', [NotificationController::class, 'delete']);
        });
    });
    
    // Add more protected routes for other user types (job seekers, etc.) here
    // Example:
    // Route::prefix('seeker')->group(function () {
    //     // Job seeker routes
    // });
});

// Test route (can be public)
Route::get('/test', function () {
    return response()->json([
        'success' => true,
        'message' => 'API is working',
        'data' => [
            'app_name' => 'ساعي - SA\'I',
            'description' => 'Hourly Jobs Made Easy',
            'version' => '1.0.0',
            'timestamp' => now()->toDateTimeString(),
            'endpoints' => [
                'Authentication' => [
                    'POST /api/register' => 'Register new user',
                    'POST /api/login' => 'Login with email/phone',
                    'POST /api/forgot-password' => 'Request password reset',
                    'POST /api/logout' => 'Logout (requires auth)',
                    'GET /api/user' => 'Get user profile (requires auth)',
                ],
                'Employer Dashboard' => [
                    'GET /api/employer/dashboard/overview' => 'Get dashboard overview stats',
                    'GET /api/employer/dashboard/recent-activity' => 'Get recent activities',
                    'GET /api/employer/dashboard/data' => 'Get complete dashboard data',
                    'GET /api/employer/dashboard/stats' => 'Get dashboard statistics',
                    'GET /api/employer/dashboard/tips' => 'Get hiring tips',
                ],
                'Employer Profile' => [
                    'GET /api/employer/profile' => 'Get employer profile',
                    'PUT /api/employer/profile' => 'Update employer profile',
                ],
                'Employer Jobs' => [
                    'GET /api/employer/jobs' => 'List job posts',
                    'POST /api/employer/jobs' => 'Create new job post',
                    'GET /api/employer/jobs/{id}' => 'Get job post details',
                    'PUT /api/employer/jobs/{id}' => 'Update job post',
                    'DELETE /api/employer/jobs/{id}' => 'Delete job post',
                    'GET /api/employer/jobs/{id}/stats' => 'Get job post statistics',
                ],
                'Employer Applications (Legacy)' => [
                    'GET /api/employer/applications' => 'List all applications',
                    'GET /api/employer/applications/{id}' => 'Get application details',
                    'PUT /api/employer/applications/{id}/status' => 'Update application status',
                    'GET /api/employer/jobs/{id}/applications' => 'Get applications for specific job',
                ],
                'Employer Applicants (New)' => [
                    'GET /api/employer/applicants' => 'List all applicants',
                    'GET /api/employer/applicants/{id}' => 'Get applicant details',
                    'PUT /api/employer/applicants/{id}/status' => 'Update applicant status',
                    'POST /api/employer/applicants/{id}/interview' => 'Schedule interview',
                    'POST /api/employer/applicants/bulk-update' => 'Bulk update applicant status',
                    'GET /api/employer/applicants/{id}/notes' => 'Get applicant notes',
                    'PUT /api/employer/applicants/{id}/notes' => 'Update applicant notes',
                    'DELETE /api/employer/applicants/{id}' => 'Delete applicant',
                    'GET /api/employer/applicants/job/{jobId}' => 'Get job applicants',
                ],
                'Employer Interviews' => [
                    'GET /api/employer/interviews' => 'List all interviews',
                    'GET /api/employer/interviews/{id}' => 'Get interview details',
                    'PUT /api/employer/interviews/{id}' => 'Update interview',
                    'PUT /api/employer/interviews/{id}/status' => 'Update interview status',
                    'POST /api/employer/interviews/{id}/feedback' => 'Add interview feedback',
                    'POST /api/employer/interviews/{id}/reschedule' => 'Reschedule interview',
                    'DELETE /api/employer/interviews/{id}' => 'Delete interview',
                    'GET /api/employer/interviews/today' => 'Get today\'s interviews',
                    'GET /api/employer/interviews/calendar' => 'Get calendar interviews',
                ],
                'Employer Notifications' => [
                    'GET /api/employer/notifications' => 'List notifications',
                    'GET /api/employer/notifications/unread-count' => 'Get unread count',
                    'GET /api/employer/notifications/preferences' => 'Get notification preferences',
                    'PUT /api/employer/notifications/preferences' => 'Update notification preferences',
                    'POST /api/employer/notifications/mark-all-read' => 'Mark all as read',
                    'POST /api/employer/notifications/clear-all' => 'Clear all notifications',
                    'PUT /api/employer/notifications/{id}/read' => 'Mark as read',
                    'DELETE /api/employer/notifications/{id}' => 'Delete notification',
                ],
                'System' => [
                    'GET /api/health' => 'API health check',
                    'GET /api/test' => 'API test endpoint',
                ]
            ]
        ]
    ]);
});