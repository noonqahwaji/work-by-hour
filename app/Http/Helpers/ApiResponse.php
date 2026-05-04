<?php

namespace App\Http\Helpers;

class ApiResponse
{
    public static function success($data = null, $message = 'Success', $statusCode = 200)
    {
        return response()->json([
            'success' => true,
            'message' => $message,
            'data' => $data
        ], $statusCode);
    }

    public static function error($message = 'Error occurred', $errors = null, $statusCode = 400)
    {
        return response()->json([
            'success' => false,
            'message' => $message,
            'errors' => $errors
        ], $statusCode);
    }

    public static function unauthorized($message = 'Unauthorized')
    {
        return self::error($message, null, 401);
    }

    public static function notFound($message = 'Resource not found')
    {
        return self::error($message, null, 404);
    }

    public static function validationError($errors)
    {
        return self::error('Validation failed', $errors, 422);
    }
}