<?php

return [
    /*
    |--------------------------------------------------------------------------
    | Cross-Origin Resource Sharing (CORS) Configuration
    |--------------------------------------------------------------------------
    |
    | Here you may configure your settings for cross-origin resource sharing
    | or "CORS". This determines what cross-origin operations may execute
    | in web browsers. You are free to adjust these settings as needed.
    |
    | To learn more: https://developer.mozilla.org/en-US/docs/Web/HTTP/CORS
    |
    */

    'paths' => [
        'api/*', 
        'sanctum/csrf-cookie',
        'login',
        'logout',
        'register',
        'forgot-password',
        'check-availability',
        'health',
        'test',
    ],

    'allowed_methods' => ['*'],

    'allowed_origins' => [
        env('FRONTEND_URL', 'http://localhost:8080'),
        'http://localhost:3000',
        'http://localhost:5000',
        'http://localhost:8000',
        'http://localhost:8888',
        'http://127.0.0.1:8000',
        'http://127.0.0.1:3000',
        'http://10.0.2.2:8000',
        'http://10.0.2.2',
        'http://192.168.1.*',
        'capacitor://localhost',
        'ionic://localhost',
    ],

    'allowed_origins_patterns' => [
        '/^http:\/\/localhost:\d+$/',
        '/^http:\/\/127\.0\.0\.1:\d+$/',
        '/^http:\/\/10\.0\.2\.2(:\d+)?$/',
        '/^http:\/\/192\.168\.1\.\d+(:\d+)?$/',
    ],

    'allowed_headers' => [
        'Authorization',
        'Content-Type',
        'X-Requested-With',
        'Accept',
        'X-XSRF-TOKEN',
        'X-CSRF-TOKEN',
        'Origin',
        'Cookie',
        'Cache-Control',
        'User-Agent',
        'X-Api-Version',
        'X-App-Version',
        'X-Platform',
        'X-Device-ID',
        'X-Device-Type',
        'Accept-Language',
        'Accept-Encoding',
    ],

    'exposed_headers' => [
        'Authorization',
        'X-RateLimit-Limit',
        'X-RateLimit-Remaining',
        'X-RateLimit-Reset',
        'X-Pagination-Total',
        'X-Pagination-Page',
        'X-Pagination-Limit',
        'X-Pagination-Pages',
        'Link',
        'Content-Disposition',
        'X-API-Response-Time',
    ],

    'max_age' => 60 * 60 * 24, // 24 hours

    'supports_credentials' => true,
];