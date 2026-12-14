<?php

namespace App\Http\Controllers;

use App\Models\Payment;
use App\Models\StorageRequest;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class PaymentController extends Controller
{
    // ==========================================
    // MEMBUAT TAGIHAN PEMBAYARAN QRIS
    // PEMBAYARAN WAJIB 100%
    // ==========================================

    public function store(Request $request, $id)
    {
        $validated = $request->validate([
            'payment_method' => 'required|in:qris',
        ]);

        return DB::transaction(function () use (
            $request,
            $id,
            $validated
        ) {

            $storageRequest = StorageRequest::where(
                'user_id',
                $request->user()->id
            )
                ->lockForUpdate()
                ->find($id);

            if (!$storageRequest) {
                return response()->json([
                    'success' => false,
                    'message' => 'Permohonan penitipan tidak ditemukan.',
                ], 404);
            }

            if ($storageRequest->status !== 'pending') {
                return response()->json([
                    'success' => false,
                    'message' => 'Permohonan ini tidak dapat dibayar.',
                ], 422);
            }

            $amount = (int) round(
                (float) $storageRequest->total_price
            );

            if ($amount <= 0) {
                return response()->json([
                    'success' => false,
                    'message' => 'Total pembayaran tidak valid.',
                ], 422);
            }

            $existingPayment = Payment::where(
                'storage_request_id',
                $storageRequest->id
            )
                ->lockForUpdate()
                ->first();

            if ($existingPayment) {

                if ($existingPayment->status === 'pending') {
                    $existingPayment->update([
                        'payment_method' => 'qris',
                        'amount' => $amount,
                    ]);
                }

                return response()->json([
                    'success' => true,
                    'message' => 'Tagihan pembayaran sudah tersedia.',
                    'data' => $existingPayment
                        ->fresh()
                        ->load([
                            'storageRequest.storagePlace',
                            'storageRequest.storageSlot',
                        ]),
                ]);
            }

            $payment = Payment::create([
                'storage_request_id' => $storageRequest->id,
                'payment_code' => 'PAY-' . Str::upper(
                    Str::random(10)
                ),
                'payment_method' => 'qris',
                'amount' => $amount,
                'status' => 'pending',
                'expires_at' => now()->addHours(24),
            ]);

            return response()->json([
                'success' => true,
                'message' => 'Tagihan QRIS berhasil dibuat.',
                'data' => $payment
                    ->load([
                        'storageRequest.storagePlace',
                        'storageRequest.storageSlot',
                    ]),
            ], 201);
        });
    }


    // ==========================================
    // MELIHAT DETAIL PEMBAYARAN
    // ==========================================

    public function show(Request $request, $id)
    {
        $payment = Payment::with([
            'storageRequest.storagePlace',
            'storageRequest.storageSlot',
        ])
            ->whereHas('storageRequest', function ($query) use ($request) {
                $query->where(
                    'user_id',
                    $request->user()->id
                );
            })
            ->find($id);

        if (!$payment) {
            return response()->json([
                'success' => false,
                'message' => 'Data pembayaran tidak ditemukan.',
            ], 404);
        }

        return response()->json([
            'success' => true,
            'message' => 'Detail pembayaran berhasil diambil.',
            'data' => $payment,
        ]);
    }


    // ==========================================
    // SIMULASI PEMBAYARAN QRIS BERHASIL
    // KHUSUS DEVELOPMENT
    // PEMBAYARAN DAN PENITIPAN DISETUJUI OTOMATIS
    // ==========================================

    public function simulateSuccess(Request $request, $id)
    {
        abort_unless(
            app()->environment(['local', 'testing']),
            404
        );

        return DB::transaction(function () use ($request, $id) {

            $paymentData = Payment::find($id);

            if (!$paymentData) {
                return response()->json([
                    'success' => false,
                    'message' => 'Data pembayaran tidak ditemukan.',
                ], 404);
            }

            $storageRequest = StorageRequest::where(
                'user_id',
                $request->user()->id
            )
                ->lockForUpdate()
                ->find($paymentData->storage_request_id);

            if (!$storageRequest) {
                return response()->json([
                    'success' => false,
                    'message' => 'Data pembayaran tidak ditemukan.',
                ], 404);
            }

            $payment = Payment::whereKey($id)
                ->lockForUpdate()
                ->first();

            if (!$payment) {
                return response()->json([
                    'success' => false,
                    'message' => 'Data pembayaran tidak ditemukan.',
                ], 404);
            }

            if ($payment->payment_method !== 'qris') {
                return response()->json([
                    'success' => false,
                    'message' => 'Metode pembayaran bukan QRIS.',
                ], 422);
            }

            // Jika pembayaran sudah lunas
            if (
                $payment->status === 'paid' &&
                $storageRequest->status === 'approved'
            ) {
                return response()->json([
                    'success' => true,
                    'message' => 'Pembayaran sudah lunas dan permohonan sudah disetujui.',
                    'data' => $payment
                        ->fresh()
                        ->load([
                            'storageRequest.storagePlace',
                            'storageRequest.storageSlot',
                        ]),
                ]);
            }

            if ($storageRequest->status !== 'pending') {
                return response()->json([
                    'success' => false,
                    'message' => 'Permohonan tidak dapat diproses karena statusnya bukan pending.',
                ], 422);
            }

            if ($payment->status !== 'pending') {
                return response()->json([
                    'success' => false,
                    'message' => 'Pembayaran ini tidak berstatus pending.',
                ], 422);
            }

            if (
                $payment->expires_at &&
                $payment->expires_at->isPast()
            ) {
                return response()->json([
                    'success' => false,
                    'message' => 'Batas waktu pembayaran telah berakhir.',
                ], 422);
            }

            $expectedAmount = (int) round(
                (float) $storageRequest->total_price
            );

            if ((int) $payment->amount !== $expectedAmount) {
                return response()->json([
                    'success' => false,
                    'message' => 'Nominal pembayaran tidak sesuai dengan total biaya penitipan.',
                ], 422);
            }

            // 1. Mengubah pembayaran menjadi lunas
            $payment->update([
                'status' => 'paid',
                'paid_at' => now(),
            ]);

            // 2. Menyetujui permohonan
            $storageRequest->update([
                'status' => 'approved',
            ]);

            // 3. Mengambil data pembayaran beserta relasinya
            $payment->refresh();

            $payment->load([
                'storageRequest.storagePlace',
                'storageRequest.storageSlot',
            ]);

            return response()->json([
                'success' => true,
                'message' => 'Pembayaran berhasil. Permohonan penitipan otomatis disetujui.',
                'data' => $payment,
            ]);
        });
    }
}
