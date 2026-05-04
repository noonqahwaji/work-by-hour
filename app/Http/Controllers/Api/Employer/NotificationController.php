<?php

namespace App\Http\Controllers\Api\Employer;

use App\Http\Controllers\Controller;
use App\Models\Notification;
use App\Models\NotificationPreference;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;

class NotificationController extends Controller
{
    public function index(Request $request)
    {
        $user = Auth::user();
        
        $notifications = $user->notifications()
            ->when($request->has('unread'), function ($query) {
                return $query->whereNull('read_at');
            })
            ->when($request->has('type'), function ($query) use ($request) {
                return $query->where('type', 'LIKE', '%' . $request->type . '%');
            })
            ->orderBy('created_at', 'desc')
            ->paginate($request->per_page ?? 20);
        
        // Format notifications for response
        $formattedNotifications = $notifications->map(function ($notification) {
            return [
                'id' => $notification->id,
                'type' => $notification->data['type'] ?? 'unknown',
                'title' => $notification->data['title'] ?? '',
                'message' => $notification->data['message'] ?? '',
                'data' => $notification->data,
                'read_at' => $notification->read_at,
                'created_at' => $notification->created_at->toISOString(),
                'time_ago' => $notification->created_at->diffForHumans(),
                'is_read' => !is_null($notification->read_at),
            ];
        });
        
        return response()->json([
            'data' => $formattedNotifications,
            'meta' => [
                'total' => $notifications->total(),
                'unread_count' => $user->unreadNotifications()->count(),
                'current_page' => $notifications->currentPage(),
                'last_page' => $notifications->lastPage(),
            ]
        ]);
    }
    
    public function markAsRead($id)
    {
        $user = Auth::user();
        $notification = $user->notifications()->where('id', $id)->firstOrFail();
        
        $notification->markAsRead();
        
        return response()->json([
            'message' => 'Notification marked as read',
            'data' => $notification
        ]);
    }
    
    public function markAllAsRead()
    {
        $user = Auth::user();
        $user->unreadNotifications()->update(['read_at' => now()]);
        
        return response()->json([
            'message' => 'All notifications marked as read',
            'unread_count' => 0
        ]);
    }
    
    public function delete($id)
    {
        $user = Auth::user();
        $notification = $user->notifications()->where('id', $id)->firstOrFail();
        
        $notification->delete();
        
        return response()->json([
            'message' => 'Notification deleted successfully'
        ]);
    }
    
    public function clearAll()
    {
        $user = Auth::user();
        $user->notifications()->delete();
        
        return response()->json([
            'message' => 'All notifications cleared'
        ]);
    }
    
    public function getPreferences()
    {
        $user = Auth::user();
        $preferences = $user->notificationPreferences;
        
        $defaultPreferences = [
            'new_applicant' => ['email' => true, 'push' => true, 'in_app' => true],
            'interview_scheduled' => ['email' => true, 'push' => true, 'in_app' => true],
            'interview_reminder' => ['email' => true, 'push' => true, 'in_app' => true],
            'job_status_change' => ['email' => true, 'push' => true, 'in_app' => true],
            'message_received' => ['email' => false, 'push' => true, 'in_app' => true],
            'application_status' => ['email' => true, 'push' => false, 'in_app' => true],
        ];
        
        // Merge with existing preferences
        $mergedPreferences = collect($defaultPreferences)->map(function ($defaults, $type) use ($preferences) {
            $pref = $preferences->where('type', $type)->first();
            return $pref ? [
                'email' => $pref->email,
                'push' => $pref->push,
                'in_app' => $pref->in_app,
            ] : $defaults;
        });
        
        return response()->json([
            'data' => $mergedPreferences
        ]);
    }
    
    public function updatePreferences(Request $request)
    {
        $user = Auth::user();
        
        $request->validate([
            'preferences' => 'required|array',
            'preferences.*.email' => 'boolean',
            'preferences.*.push' => 'boolean',
            'preferences.*.in_app' => 'boolean',
        ]);
        
        foreach ($request->preferences as $type => $settings) {
            NotificationPreference::updateOrCreate(
                [
                    'user_id' => $user->id,
                    'type' => $type,
                ],
                [
                    'email' => $settings['email'] ?? true,
                    'push' => $settings['push'] ?? true,
                    'in_app' => $settings['in_app'] ?? true,
                ]
            );
        }
        
        return response()->json([
            'message' => 'Notification preferences updated successfully'
        ]);
    }
    
    public function getUnreadCount()
    {
        $user = Auth::user();
        $count = $user->unreadNotifications()->count();
        
        return response()->json([
            'data' => [
                'count' => $count,
                'has_unread' => $count > 0,
            ]
        ]);
    }
}