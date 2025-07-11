<?php

use App\Models\Counter;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| Web Routes
|--------------------------------------------------------------------------
|
| Here is where you can register web routes for your application. These
| routes are loaded by the RouteServiceProvider within a group which
| contains the "web" middleware group. Now create something great!
|
*/

Route::get('/', function () {
    $value = Counter::sum('count');
    return view('welcome', ['value' => $value]);
});

Route::get('/health', function () {
    return response()->json(['status' => 'ok']);
});

// Prometheus metrics endpoint
Route::get('/metrics', function () {
    $counterValue = Counter::sum('count');
    $totalRequests = Counter::count();
    
    $metrics = [
        '# HELP laravel_counter_total Total counter value',
        '# TYPE laravel_counter_total counter',
        'laravel_counter_total ' . $counterValue,
        '',
        '# HELP laravel_requests_total Total number of requests',
        '# TYPE laravel_requests_total counter',
        'laravel_requests_total ' . $totalRequests,
        '',
        '# HELP laravel_up Application status',
        '# TYPE laravel_up gauge',
        'laravel_up 1'
    ];
    
    return response(implode("\n", $metrics), 200)
        ->header('Content-Type', 'text/plain');
});

