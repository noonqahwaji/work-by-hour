<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EmployerMiddleware
{
    public function handle(Request $request, Closure $next): Response
    {
        if (!$request->user() || !$request->user()->employerProfile) {
            return response()->json(['error' => 'Unauthorized. Employer access required.'], 403);
        }
        
        return $next($request);
    }
}