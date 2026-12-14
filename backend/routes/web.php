
<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\ProviderDashboardController;

Route::get('/', function () {
    return redirect()->route('provider.login');
});

Route::get('/provider/login', [
    ProviderDashboardController::class,
    'showLogin'
])->name('provider.login');

Route::post('/provider/login', [
    ProviderDashboardController::class,
    'login'
])->name('provider.login.process');

Route::prefix('provider')->name('provider.')->group(function () {
    Route::get('/dashboard', [
        ProviderDashboardController::class,
        'dashboard'
    ])->name('dashboard');

    Route::post('/logout', [
        ProviderDashboardController::class,
        'logout'
    ])->name('logout');
});
