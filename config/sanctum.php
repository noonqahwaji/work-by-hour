<?php

use Laravel\Sanctum\Sanctum;

return [
    /*
    |--------------------------------------------------------------------------
    | Stateful Domains
    |--------------------------------------------------------------------------
    |
    | Requests from the following domains / hosts will receive stateful API
    | authentication cookies. Typically, these should include your local
    | and production domains which access your API via a frontend SPA.
    |
    */

    'stateful' => explode(',', env('SANCTUM_STATEFUL_DOMAINS', implode(',', [
        'localhost',
        'localhost:3000',
        'localhost:5000',
        'localhost:8080',
        'localhost:8888',
        '127.0.0.1',
        '127.0.0.1:8000',
        '10.0.2.2',
        '10.0.2.2:8000',
        '::1',
        parse_url(env('APP_URL', 'http://localhost:8000'), PHP_URL_HOST),
    ]))),

    /*
    |--------------------------------------------------------------------------
    | Sanctum Guards
    |--------------------------------------------------------------------------
    |
    | This array contains the authentication guards that will be checked when
    | Sanctum is trying to authenticate a request. If none of these guards
    | are able to authenticate the request, Sanctum will use the bearer
    | token that's present on an incoming request for authentication.
    |
    */

    'guard' => ['web'],

    /*
    |--------------------------------------------------------------------------
    | Expiration Minutes
    |--------------------------------------------------------------------------
    |
    | This value controls the number of minutes until an issued token will be
    | considered expired. If this value is null, personal access tokens do
    | not expire. This won't tweak the lifetime of first-party sessions.
    |
    */

    'expiration' => env('SANCTUM_EXPIRATION', 10080), // 7 days default (more reasonable)

    /*
    |--------------------------------------------------------------------------
    | Token Prefix
    |--------------------------------------------------------------------------
    |
    | Sanctum can prefix new tokens in order to take advantage of numerous
    | security scanning initiatives maintained by open source platforms
    | that notify developers if they commit tokens into repositories.
    |
    */

    'token_prefix' => env('SANCTUM_TOKEN_PREFIX', 'sai_'),

    /*
    |--------------------------------------------------------------------------
    | Sanctum Middleware
    |--------------------------------------------------------------------------
    |
    | When authenticating your first-party SPA with Sanctum you may need to
    | customize some of the middleware Sanctum uses while processing the
    | request. You may change the middleware listed below as required.
    |
    */

    'middleware' => [
        'authenticate_session' => Laravel\Sanctum\Http\Middleware\AuthenticateSession::class,
        'encrypt_cookies' => Illuminate\Cookie\Middleware\EncryptCookies::class,
        'validate_csrf_token' => Illuminate\Foundation\Http\Middleware\ValidateCsrfToken::class,
    ],

    /*
    |--------------------------------------------------------------------------
    | Token Name
    |--------------------------------------------------------------------------
    |
    | The name of the token that will be used for API authentication.
    |
    */

    'token_name' => env('SANCTUM_TOKEN_NAME', 'sai_api_token'),

    /*
    |--------------------------------------------------------------------------
    | Tokenable Model
    |--------------------------------------------------------------------------
    |
    | The model that will be used to create personal access tokens.
    |
    */

    'tokenable_model' => env('SANCTUM_TOKENABLE_MODEL', Laravel\Sanctum\PersonalAccessToken::class),

    /*
    |--------------------------------------------------------------------------
    | Token Prefix Separator
    |--------------------------------------------------------------------------
    |
    | The separator that will be used between the prefix and the token.
    |
    */

    'prefix_separator' => env('SANCTUM_PREFIX_SEPARATOR', '|'),

    /*
    |--------------------------------------------------------------------------
    | Authentication Cookie Name
    |--------------------------------------------------------------------------
    |
    | The name of the cookie that will be used for authentication.
    |
    */

    'cookie' => [
        'name' => env('SANCTUM_COOKIE_NAME', 'sai_session'),
        'path' => env('SANCTUM_COOKIE_PATH', '/'),
        'domain' => env('SANCTUM_COOKIE_DOMAIN', null),
        'secure' => env('SANCTUM_COOKIE_SECURE', false), // Set to true in production with HTTPS
        'http_only' => env('SANCTUM_COOKIE_HTTP_ONLY', true),
        'same_site' => env('SANCTUM_COOKIE_SAME_SITE', 'lax'), // Important for Flutter compatibility
        'lifetime' => env('SANCTUM_COOKIE_LIFETIME', 120), // minutes
    ],

    /*
    |--------------------------------------------------------------------------
    | Token Storage
    |--------------------------------------------------------------------------
    |
    | Configure how Sanctum stores tokens. 'database' is recommended for most
    | applications. 'redis' can be used for better performance.
    |
    */

    'storage' => [
        'driver' => env('SANCTUM_STORAGE_DRIVER', 'database'),
        'connection' => env('SANCTUM_STORAGE_CONNECTION', null),
        'table' => env('SANCTUM_STORAGE_TABLE', 'personal_access_tokens'),
    ],

    /*
    |--------------------------------------------------------------------------
    | Rate Limiting
    |--------------------------------------------------------------------------
    |
    | Configure rate limiting for token creation and authentication endpoints.
    |
    */

    'rate_limiting' => [
        'enabled' => env('SANCTUM_RATE_LIMITING_ENABLED', true),
        'limit' => env('SANCTUM_RATE_LIMIT', 60), // requests per minute
        'decay_minutes' => env('SANCTUM_RATE_DECAY_MINUTES', 1),
    ],

    /*
    |--------------------------------------------------------------------------
    | Flutter Specific Configuration
    |--------------------------------------------------------------------------
    |
    | Configuration specific for Flutter mobile/web applications.
    |
    */

    'flutter' => [
        'bearer_token_header' => env('SANCTUM_BEARER_TOKEN_HEADER', 'Authorization'),
        'bearer_token_prefix' => env('SANCTUM_BEARER_TOKEN_PREFIX', 'Bearer'),
        'accept_header' => env('SANCTUM_ACCEPT_HEADER', 'application/json'),
        'content_type_header' => env('SANCTUM_CONTENT_TYPE_HEADER', 'application/json'),
        'token_refresh_threshold' => env('SANCTUM_TOKEN_REFRESH_THRESHOLD', 1440), // minutes before expiry
    ],
];