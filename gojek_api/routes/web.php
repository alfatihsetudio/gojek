<?php

use Illuminate\Support\Facades\Route;
use Illuminate\Http\Request;

Route::get('/', function () {
    return 'Mini Gojek API';
});

// Route login dummy untuk kebutuhan redirect middleware auth
Route::get('/login', function (Request $request) {
    // Untuk API, kita balikin JSON 401 saja
    return response()->json(['message' => 'Unauthenticated.'], 401);
})->name('login');
