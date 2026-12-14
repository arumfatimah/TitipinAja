
<?php

use Illuminate\Support\Facades\Route;

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\UserController;
use App\Http\Controllers\CourierController;
use App\Http\Controllers\PaymentController;
use App\Http\Controllers\StoragePlaceController;
use App\Http\Controllers\StorageRequestController;
use App\Http\Controllers\StorageSlotController;

/*
|--------------------------------------------------------------------------
| API Routes - TitipinAja
|--------------------------------------------------------------------------
*/

// ==========================================
// AUTENTIKASI (TANPA LOGIN)
// ==========================================

Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);


// ==========================================
// ROUTE YANG MEMERLUKAN LOGIN
// ==========================================

Route::middleware('auth:sanctum')->group(function () {

    // AUTENTIKASI
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::put('/change-password', [AuthController::class, 'changePassword']);


    // ==========================================
    // PROFIL PENGGUNA
    // ==========================================

    Route::put('/profile', [UserController::class, 'update']);


    // ==========================================
    // TEMPAT PENYIMPANAN
    // ==========================================

    Route::get('/storage-places', [StoragePlaceController::class, 'index']);
    Route::get('/storage-places/{id}', [StoragePlaceController::class, 'show']);
    Route::post('/storage-places', [StoragePlaceController::class, 'store']);
    // Memperbarui profil tempat penyimpanan milik penyedia
    Route::put('/storage-places/{id}', [StoragePlaceController::class, 'update']);


    // ==========================================
    // SLOT PENYIMPANAN
    // ==========================================

    Route::get('/storage-slots', [StorageSlotController::class, 'index']);
    Route::get('/storage-slots/{id}', [StorageSlotController::class, 'show']);
    Route::put('/storage-slots/{id}', [StorageSlotController::class, 'update']);


    // ==========================================
    // ESTIMASI KURIR
    // ==========================================

    Route::post('/courier/estimate', [CourierController::class, 'estimate']);


    // ==========================================
    // PEMESANAN / PENITIPAN
    // ==========================================

    Route::get('/storage-requests', [StorageRequestController::class, 'index']);
    Route::post('/storage-requests', [StorageRequestController::class, 'store']);
    Route::get('/storage-requests/{id}', [StorageRequestController::class, 'show']);

    // Cek ketersediaan slot berdasarkan tanggal
    Route::get(
        '/storage-places/{id}/availability',
        [StorageRequestController::class, 'checkAvailability']
    );

    // Pembatalan pemesanan
    Route::post(
        '/storage-requests/{id}/cancel',
        [StorageRequestController::class, 'cancel']
    );

    // Perubahan status barang oleh penyedia
    Route::patch(
        '/storage-requests/{id}/status',
        [StorageRequestController::class, 'updateStatus']
    );

    // Riwayat penitipan pelanggan
    Route::get(
        '/my-requests/{userId}',
        [StorageRequestController::class, 'myRequests']
    );

    // Pemesanan masuk untuk penyedia
    Route::get(
        '/incoming-requests/{userId}',
        [StorageRequestController::class, 'incomingRequests']
    );

    // Riwayat penyewaan penyedia
    Route::get(
        '/owner-history/{userId}',
        [StorageRequestController::class, 'ownerHistory']
    );


    // ==========================================
    // PEMBAYARAN QRIS
    // ==========================================

    Route::post(
        '/storage-requests/{id}/payment',
        [PaymentController::class, 'store']
    );

    Route::get(
        '/payments/{id}',
        [PaymentController::class, 'show']
    );

    Route::post(
        '/payments/{id}/simulate-success',
        [PaymentController::class, 'simulateSuccess']
    );

});
