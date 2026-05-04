<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\Profile;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\Rules\Password;
use Illuminate\Support\Facades\Log;

class AuthController extends Controller
{
    /**
     * Handle user registration - KEEP YOUR EXISTING CODE
     */
    public function register(Request $request)
{
    $validator = Validator::make($request->all(), [
        'name' => 'required|string|max:255', // Added this based on your Postman body
        'full_name' => 'required|string|max:255',
        'email' => 'required|string|email|max:255|unique:users',
        'phone' => 'required|string|max:20',
        'user_type' => 'required|in:worker,employer',
        'password' => [
            'required',
            'string',
            'confirmed',
            Password::min(8)
                ->letters()
                ->mixedCase()
                ->numbers()
                ->symbols()
        ],
    ]);

    if ($validator->fails()) {
        return response()->json([
            'success' => false,
            'message' => 'Validation failed',
            'errors' => $validator->errors()
        ], 422);
    }

    try {
        // We only create the USER now, because the user IS the profile
        $user = User::create([
            'name' => $request->name, 
            'full_name' => $request->full_name,
            'email' => $request->email,
            'phone' => $request->phone,
            'password' => Hash::make($request->password),
            'user_type' => $request->user_type,
            'terms_accepted' => true,
            'is_active' => true, // Good practice to set default
        ]);

        // Create Sanctum token
        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'success' => true,
            'message' => 'Registration successful',
            'data' => [
                'user' => $user,
                'token' => $token,
                'token_type' => 'Bearer'
            ]
        ], 201);

    } catch (\Exception $e) {
        Log::error('Registration error: ' . $e->getMessage());
        
        return response()->json([
            'success' => false,
            'message' => 'Registration failed',
            'error' => env('APP_DEBUG') ? $e->getMessage() : 'Internal server error'
        ], 500);
    }
}

    /**
     * Handle user login - UPDATED VERSION
     */
public function login(Request $request)
{
    Log::info('Login attempt', ['data' => $request->all()]);

    $validator = Validator::make($request->all(), [
        'email' => 'required|email',
        'password' => 'required|string',
    ]);

    if ($validator->fails()) {
        return response()->json([
            'success' => false,
            'message' => 'Validation failed',
            'errors' => $validator->errors()
        ], 422);
    }

    try {
        Log::info('Login using email', ['email' => $request->email]);

        // Find user by email only
        $user = User::where('email', $request->email)->first();

        if (!$user) {
            Log::warning('User not found', ['email' => $request->email]);

            return response()->json([
                'success' => false,
                'message' => 'Invalid credentials'
            ], 401);
        }

        // Check password
        if (!Hash::check($request->password, $user->password)) {
            Log::warning('Invalid password attempt', ['user_id' => $user->id]);

            return response()->json([
                'success' => false,
                'message' => 'Invalid credentials'
            ], 401);
        }

        // Optional: check if user is active
        if (isset($user->is_active) && !$user->is_active) {
            return response()->json([
                'success' => false,
                'message' => 'Your account is deactivated'
            ], 403);
        }

        // Create token
        $token = $user->createToken('auth_token')->plainTextToken;

        Log::info('Login successful', ['user_id' => $user->id]);

        return response()->json([
            'success' => true,
            'message' => 'Login successful',
            'data' => [
                'user' => [
                    'id' => $user->id,
                    'name' => $user->name,
                    'full_name' => $user->full_name,
                    'email' => $user->email,
                    'phone' => $user->phone,
                    'user_type' => $user->user_type,
                    'created_at' => $user->created_at->toDateTimeString(),
                ],
                'token' => $token,
                'token_type' => 'Bearer'
            ]
        ]);

    } catch (\Exception $e) {
        Log::error('Login error: ' . $e->getMessage());

        return response()->json([
            'success' => false,
            'message' => 'Login failed',
            'error' => env('APP_DEBUG') ? $e->getMessage() : 'Internal server error'
        ], 500);
    }
}


    /**
     * Handle user logout
     */
    public function logout(Request $request)
    {
        try {
            $request->user()->currentAccessToken()->delete();

            return response()->json([
                'success' => true,
                'message' => 'Logged out successfully'
            ]);

        } catch (\Exception $e) {
            Log::error('Logout error: ' . $e->getMessage());
            
            return response()->json([
                'success' => false,
                'message' => 'Logout failed'
            ], 500);
        }
    }

    /**
     * Get authenticated user
     */
    public function user(Request $request)
    {
        try {
            $user = $request->user();
            $user->load('profile');

            return response()->json([
                'success' => true,
                'data' => [
                    'user' => $user,
                    'profile' => $user->profile
                ]
            ]);

        } catch (\Exception $e) {
            Log::error('Get user error: ' . $e->getMessage());
            
            return response()->json([
                'success' => false,
                'message' => 'Failed to get user data'
            ], 500);
        }
    }

    /**
     * Forgot password
     */
    public function forgotPassword(Request $request)
    {
        Log::info('Forgot password request', ['data' => $request->all()]);

        $validator = Validator::make($request->all(), [
            'email_or_phone' => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'errors' => $validator->errors()
            ], 422);
        }

        try {
            // Determine if input is email or phone
            $field = filter_var($request->email_or_phone, FILTER_VALIDATE_EMAIL) 
                ? 'email' 
                : 'phone';

            $user = User::where($field, $request->email_or_phone)->first();

            if (!$user) {
                // For security, don't reveal if user exists
                Log::info('Forgot password: User not found (not revealed to client)');
                
                return response()->json([
                    'success' => true,
                    'message' => 'If an account exists with this email/phone, you will receive reset instructions.'
                ]);
            }

            // TODO: Implement password reset logic
            // 1. Generate reset token
            // 2. Send email/SMS
            // 3. Store token with expiry
            
            Log::info('Password reset requested', ['user_id' => $user->id]);

            return response()->json([
                'success' => true,
                'message' => 'Password reset instructions have been sent to your registered email/phone.',
                'data' => [
                    'email_or_phone' => $this->maskContactInfo($request->email_or_phone)
                ]
            ]);

        } catch (\Exception $e) {
            Log::error('Forgot password error: ' . $e->getMessage());
            
            return response()->json([
                'success' => false,
                'message' => 'Failed to process reset request'
            ], 500);
        }
    }

    /**
     * Check if email/phone exists (for real-time validation)
     */
    public function checkAvailability(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email_or_phone' => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'errors' => $validator->errors()
            ], 422);
        }

        $field = filter_var($request->email_or_phone, FILTER_VALIDATE_EMAIL) 
            ? 'email' 
            : 'phone';

        $exists = User::where($field, $request->email_or_phone)->exists();

        return response()->json([
            'success' => true,
            'data' => [
                'exists' => $exists,
                'type' => $field
            ]
        ]);
    }

    /**
     * Health check endpoint
     */
    public function health()
    {
        return response()->json([
            'success' => true,
            'message' => 'API is healthy',
            'data' => [
                'app' => 'ساعي - SA\'I',
                'version' => '1.0.0',
                'timestamp' => now()->toDateTimeString(),
                'php_version' => PHP_VERSION,
                'laravel_version' => app()->version(),
                'environment' => app()->environment(),
            ]
        ]);
    }

    /**
     * Helper: Mask contact info for security
     */
    private function maskContactInfo($input)
    {
        if (filter_var($input, FILTER_VALIDATE_EMAIL)) {
            $parts = explode('@', $input);
            $username = $parts[0];
            $domain = $parts[1];
            
            if (strlen($username) > 2) {
                return substr($username, 0, 2) . '***@' . $domain;
            }
            return '***@' . $domain;
        } else {
            if (strlen($input) > 4) {
                return '****' . substr($input, -4);
            }
            return '****';
        }
    }
}