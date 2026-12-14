<?php

namespace App\Http\Controllers;

use App\Models\StorageRequest;
use App\Models\StorageSlot;
use App\Models\StoragePlace;
use Illuminate\Http\Request;
use Illuminate\Support\Str;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;
use Carbon\Carbon;

class StorageRequestController extends Controller
{
    private const ACTIVE_STATUSES = [
        'pending',
        'approved',
        'checked_in',
    ];

    // ==========================================
    // MELIHAT RIWAYAT PEMESANAN SESUAI ROLE
    // ==========================================

    public function index(Request $request)
    {
        $user = $request->user();

        $query = StorageRequest::with([
            'user',
            'storagePlace',
            'storageSlot'
        ]);

        if ($user->role === 'pelanggan') {
            $query->where('user_id', $user->id);
        } else {
            $query->whereHas('storagePlace', function ($query) use ($user) {
                $query->where('user_id', $user->id);
            });
        }

        return response()->json([
            'success' => true,
            'message' => 'Data pemesanan berhasil diambil.',
            'data' => $query->latest()->get()
        ]);
    }

    // ==========================================
    // DETAIL PEMESANAN
    // ==========================================

    public function show(Request $request, $id)
    {
        $user = $request->user();

        $requestData = StorageRequest::with([
            'user',
            'storagePlace',
            'storageSlot',
            'payment'
        ])->find($id);

        if (!$requestData) {
            return response()->json([
                'success' => false,
                'message' => 'Pemesanan tidak ditemukan.'
            ], 404);
        }

        if (
            $user->role === 'pelanggan' &&
            (int) $requestData->user_id !== (int) $user->id
        ) {
            return response()->json([
                'success' => false,
                'message' => 'Kamu tidak memiliki akses ke pemesanan ini.'
            ], 403);
        }

        if (
            $user->role === 'penyedia' &&
            (int) $requestData->storagePlace->user_id !== (int) $user->id
        ) {
            return response()->json([
                'success' => false,
                'message' => 'Kamu tidak memiliki akses ke pemesanan ini.'
            ], 403);
        }

        return response()->json([
            'success' => true,
            'message' => 'Detail pemesanan berhasil diambil.',
            'data' => $requestData
        ]);
    }


    // ==========================================
    // CEK KETERSEDIAAN SLOT BERDASARKAN TANGGAL
    // ==========================================

    public function checkAvailability(Request $request, $id)
    {
        $validated = $request->validate([
            'start_date' => 'required|date|after_or_equal:today',
            'end_date' => 'required|date|after:start_date',
        ]);

        $place = StoragePlace::whereKey($id)
            ->where('status', 'active')
            ->first();

        if (!$place) {
            return response()->json([
                'success' => false,
                'message' => 'Tempat penyimpanan tidak ditemukan atau tidak aktif.',
            ], 404);
        }

        $startDate = Carbon::parse($validated['start_date'])->toDateString();
        $endDate = Carbon::parse($validated['end_date'])->toDateString();

        $slots = StorageSlot::where('storage_place_id', $place->id)
            ->orderBy('id')
            ->get();

        $availability = $slots->map(function ($slot) use ($startDate, $endDate) {
            $bookings = StorageRequest::where('storage_slot_id', $slot->id)
                ->whereIn('status', self::ACTIVE_STATUSES)
                ->whereDate('start_date', '<', $endDate)
                ->whereDate('end_date', '>', $startDate)
                ->get(['start_date', 'end_date', 'quantity']);

            // Menghitung reservasi maksimum pada rentang tanggal yang dipilih.
            $events = [
                $startDate => 0,
                $endDate => 0,
            ];

            foreach ($bookings as $booking) {
                $bookingStart = Carbon::parse($booking->start_date)->toDateString();
                $bookingEnd = Carbon::parse($booking->end_date)->toDateString();

                $overlapStart = max($bookingStart, $startDate);
                $overlapEnd = min($bookingEnd, $endDate);
                $quantity = (int) $booking->quantity;

                $events[$overlapStart] = ($events[$overlapStart] ?? 0) + $quantity;
                $events[$overlapEnd] = ($events[$overlapEnd] ?? 0) - $quantity;
            }

            ksort($events);

            $reserved = 0;
            $maximumReserved = 0;

            foreach ($events as $date => $change) {
                $reserved += $change;

                if ($date < $endDate) {
                    $maximumReserved = max($maximumReserved, $reserved);
                }
            }

            $capacity = (int) $slot->capacity;
            $remaining = max(0, $capacity - $maximumReserved);
            $active = (bool) $slot->is_available;

            return [
                'id' => (int) $slot->id,
                'storage_place_id' => (int) $slot->storage_place_id,
                'slot_name' => $slot->slot_name,
                'size' => $slot->size,
                'price_per_day' => $slot->price_per_day,
                'capacity' => $capacity,
                'reserved' => $maximumReserved,
                'remaining' => $remaining,
                'is_available' => $active && $remaining > 0,
                'status' => !$active
                    ? 'inactive'
                    : ($remaining > 0 ? 'available' : 'full'),
            ];
        })->values();

        return response()->json([
            'success' => true,
            'message' => 'Ketersediaan slot berhasil diperiksa.',
            'data' => [
                'storage_place' => $place,
                'start_date' => $startDate,
                'end_date' => $endDate,
                'slots' => $availability,
            ],
        ]);
    }

    // ==========================================
    // MEMBUAT PEMESANAN
    // ==========================================

    public function store(Request $request)
    {
        $user = $request->user();

        $validated = $request->validate([
            'storage_place_id' => 'required|exists:storage_places,id',
            'storage_slot_id' => 'required|exists:storage_slots,id',

            'item_name' => 'required|string|max:255',
            'item_category' => 'required|string|max:100',
            'item_description' => 'nullable|string',
            'quantity' => 'required|integer|min:1',

            'estimated_weight' => 'nullable|numeric|gt:0',
            'photo' => 'required|image|mimes:jpg,jpeg,png,webp|max:5120',
            'special_notes' => 'nullable|string',

            'start_date' => 'required|date|after_or_equal:today',
            'end_date' => 'required|date|after:start_date',

            // Detail metode pengiriman
            'delivery_method' => 'required|in:self,courier',
            'pickup_address' => 'required_if:delivery_method,courier|nullable|string|max:1000',
            'pickup_latitude' => 'required_if:delivery_method,courier|nullable|numeric|between:-90,90',
            'pickup_longitude' => 'required_if:delivery_method,courier|nullable|numeric|between:-180,180',
        ]);

        // Nilai ongkir dari aplikasi tidak dipercaya.
        // Backend menghitung ulang ongkir berdasarkan koordinat dan rute OSRM.
        $deliveryMethod = $validated['delivery_method'];
        $pickupAddress = null;
        $pickupLatitude = null;
        $pickupLongitude = null;
        $distanceKm = null;
        $deliveryFee = 0;

        if ($deliveryMethod === 'courier') {
            $pickupAddress = trim($validated['pickup_address']);
            $pickupLatitude = (float) $validated['pickup_latitude'];
            $pickupLongitude = (float) $validated['pickup_longitude'];

            $placeForRoute = StoragePlace::find($validated['storage_place_id']);

            if (
                !$placeForRoute ||
                $placeForRoute->latitude === null ||
                $placeForRoute->longitude === null
            ) {
                return response()->json([
                    'success' => false,
                    'message' => 'Koordinat tempat penyimpanan belum tersedia. Silakan pilih tempat lain atau hubungi penyedia.',
                ], 422);
            }

            try {
                $routeUrl = sprintf(
                    'https://router.project-osrm.org/route/v1/driving/%s,%s;%s,%s',
                    $pickupLongitude,
                    $pickupLatitude,
                    (float) $placeForRoute->longitude,
                    (float) $placeForRoute->latitude
                );

                $routeResponse = Http::timeout(15)->get($routeUrl, [
                    'overview' => 'false',
                    'alternatives' => 'false',
                    'steps' => 'false',
                ]);

                if (!$routeResponse->successful()) {
                    throw new \RuntimeException('Layanan rute tidak merespons.');
                }

                $routeData = $routeResponse->json();
                $distanceMeters = data_get($routeData, 'routes.0.distance');

                if (
                    data_get($routeData, 'code') !== 'Ok' ||
                    !is_numeric($distanceMeters)
                ) {
                    throw new \RuntimeException('Rute penjemputan tidak ditemukan.');
                }

                $distanceKm = round(((float) $distanceMeters) / 1000, 2);

                // Tarif: 0-5 km gratis; setelah itu Rp13.000 untuk 1 km pertama,
                // lalu bertambah Rp3.000 untuk setiap kilometer berikutnya.
                if ($distanceKm > 5) {
                    $extraKilometers = (int) ceil($distanceKm - 5);
                    $deliveryFee = 13000 + (($extraKilometers - 1) * 3000);
                }
            } catch (\Throwable $error) {
                return response()->json([
                    'success' => false,
                    'message' => 'Gagal menghitung rute dan biaya kurir. Periksa koneksi internet, lalu coba lagi.',
                ], 502);
            }
        }

        return DB::transaction(function () use (
            $validated,
            $user,
            $request,
            $deliveryMethod,
            $pickupAddress,
            $pickupLatitude,
            $pickupLongitude,
            $distanceKm,
            $deliveryFee
        ) {

            // Mengunci slot selama pemeriksaan kapasitas
            $slot = StorageSlot::whereKey(
                $validated['storage_slot_id']
            )->lockForUpdate()->first();

            if (!$slot) {
                return response()->json([
                    'success' => false,
                    'message' => 'Slot penyimpanan tidak ditemukan.'
                ], 404);
            }

            // Memastikan tempat penyimpanan aktif
            $place = StoragePlace::find(
                $validated['storage_place_id']
            );

            if (!$place || $place->status !== 'active') {
                return response()->json([
                    'success' => false,
                    'message' => 'Tempat penyimpanan tidak aktif atau tidak ditemukan.'
                ], 422);
            }

            // Memastikan slot sesuai dengan tempat penyimpanan
            if (
                (int) $slot->storage_place_id !==
                (int) $validated['storage_place_id']
            ) {
                return response()->json([
                    'success' => false,
                    'message' => 'Slot tidak sesuai dengan tempat penyimpanan.'
                ], 422);
            }

            // Memeriksa ukuran slot
            $size = strtoupper(trim($slot->size));

            if (!in_array($size, ['S', 'M', 'L', 'XL'], true)) {
                return response()->json([
                    'success' => false,
                    'message' => 'Ukuran slot tidak valid.'
                ], 422);
            }

            // Mengambil harga langsung dari database
            $dailyPrice = (float) $slot->price_per_day;

            if ($dailyPrice <= 0) {
                return response()->json([
                    'success' => false,
                    'message' => 'Harga slot belum ditentukan.'
                ], 422);
            }

            if (!$slot->is_available) {
                return response()->json([
                    'success' => false,
                    'message' => 'Slot penyimpanan tidak tersedia.'
                ], 422);
            }

            $startDate = Carbon::parse($validated['start_date']);
            $endDate = Carbon::parse($validated['end_date']);

            $requestStart = $startDate->toDateString();
            $requestEnd = $endDate->toDateString();

            // Mengambil pemesanan aktif yang bertumpang tindih
            $existingRequests = StorageRequest::where(
                'storage_slot_id',
                $slot->id
            )
            ->whereIn('status', self::ACTIVE_STATUSES)
            ->whereDate('start_date', '<', $requestEnd)
            ->whereDate('end_date', '>', $requestStart)
            ->get([
                'start_date',
                'end_date',
                'quantity'
            ]);

            // Menghitung penggunaan kapasitas per tanggal
            $events = [
                $requestStart => 0,
                $requestEnd => 0,
            ];

            foreach ($existingRequests as $booking) {

                $bookingStart = Carbon::parse(
                    $booking->start_date
                )->toDateString();

                $bookingEnd = Carbon::parse(
                    $booking->end_date
                )->toDateString();

                $overlapStart = max(
                    $bookingStart,
                    $requestStart
                );

                $overlapEnd = min(
                    $bookingEnd,
                    $requestEnd
                );

                $quantity = (int) $booking->quantity;

                $events[$overlapStart] =
                    ($events[$overlapStart] ?? 0) + $quantity;

                $events[$overlapEnd] =
                    ($events[$overlapEnd] ?? 0) - $quantity;
            }

            ksort($events);

            $reservedQuantity = 0;
            $maximumExistingOccupancy = 0;
            $maximumTotalOccupancy = 0;

            foreach ($events as $date => $change) {

                $reservedQuantity += $change;

                if ($date >= $requestEnd) {
                    continue;
                }

                $maximumExistingOccupancy = max(
                    $maximumExistingOccupancy,
                    $reservedQuantity
                );

                $totalRequired =
                    $reservedQuantity + $validated['quantity'];

                $maximumTotalOccupancy = max(
                    $maximumTotalOccupancy,
                    $totalRequired
                );

                if ($totalRequired > $slot->capacity) {
                    return response()->json([
                        'success' => false,
                        'message' => 'Kapasitas slot tidak mencukupi untuk tanggal yang dipilih.',
                        'data' => [
                            'kapasitas_total' => (int) $slot->capacity,
                            'kapasitas_terpesan' => $reservedQuantity,
                            'kapasitas_tersedia' => max(
                                0,
                                (int) $slot->capacity - $reservedQuantity
                            ),
                            'tanggal_bentrok' => $date,
                            'jumlah_diminta' => (int) $validated['quantity'],
                        ]
                    ], 422);
                }
            }

            // Menghitung durasi penitipan
            $duration = (int) $startDate->diffInDays($endDate);

            // Menghitung paket bulanan, mingguan, dan harian
            $monthlyPackages = intdiv($duration, 30);
            $remainingDays = $duration % 30;

            $weeklyPackages = intdiv($remainingDays, 7);
            $dailyRemainder = $remainingDays % 7;

            // Diskon bulanan 20%
            $monthlyPrice = $dailyPrice * 30 * 0.80;

            // Diskon mingguan 10%
            $weeklyPrice = $dailyPrice * 7 * 0.90;

            // Total harga satu barang
            $pricePerItem =
                ($monthlyPackages * $monthlyPrice) +
                ($weeklyPackages * $weeklyPrice) +
                ($dailyRemainder * $dailyPrice);

            // Total biaya penitipan seluruh barang
            $storageSubtotal = round(
                $pricePerItem * $validated['quantity'],
                2
            );

            // Total akhir mencakup biaya penitipan dan ongkir kurir.
            $totalPrice = $storageSubtotal + $deliveryFee;

            // Menyimpan foto barang jika pelanggan mengunggahnya
            $photoPath = null;

            if ($request->hasFile('photo')) {
                $photoPath = $request->file('photo')->store(
                    'storage-request-photos',
                    'public'
                );
            }

            // Membuat data pemesanan
            $requestData = StorageRequest::create([
                'request_code' => 'TJA-' . strtoupper(Str::random(8)),

                'user_id' => $user->id,
                'storage_place_id' => $validated['storage_place_id'],
                'storage_slot_id' => $validated['storage_slot_id'],

                'item_name' => $validated['item_name'],
                'item_category' => $validated['item_category'],
                'item_description' => $validated['item_description'] ?? null,
                'quantity' => $validated['quantity'],
                'estimated_weight' => $validated['estimated_weight'] ?? null,
                'photo_path' => $photoPath,
                'special_notes' => $validated['special_notes'] ?? null,

                'start_date' => $validated['start_date'],
                'end_date' => $validated['end_date'],

                // Detail pengiriman per pemesanan
                'delivery_method' => $deliveryMethod,
                'pickup_address' => $pickupAddress,
                'pickup_latitude' => $pickupLatitude,
                'pickup_longitude' => $pickupLongitude,
                'distance_km' => $distanceKm,
                'delivery_fee' => $deliveryFee,

                'total_price' => $totalPrice,
                'status' => 'pending',
            ]);

            return response()->json([
                'success' => true,
                'message' => 'Permohonan penitipan berhasil dibuat. Silakan lanjutkan pembayaran.',

                'data' => $requestData->load([
                    'user',
                    'storagePlace',
                    'storageSlot',
                    'payment'
                ]),

                'price_details' => [
                    'size' => $size,
                    'daily_price' => $dailyPrice,
                    'duration_days' => $duration,
                    'monthly_packages' => $monthlyPackages,
                    'weekly_packages' => $weeklyPackages,
                    'remaining_days' => $dailyRemainder,
                    'quantity' => $validated['quantity'],
                    'maximum_existing_occupancy' => $maximumExistingOccupancy,
                    'available_capacity_after_booking' =>
                        (int) $slot->capacity - $maximumTotalOccupancy,
                    'storage_subtotal' => $storageSubtotal,
                    'delivery_method' => $deliveryMethod,
                    'distance_km' => $distanceKm,
                    'delivery_fee' => $deliveryFee,
                    'total_price' => $totalPrice,
                ]
            ], 201);
        });
    }

    // ==========================================
    // PEMBATALAN PEMESANAN PELANGGAN
    // ==========================================

    public function cancel(Request $request, $id)
    {
        $user = $request->user();

        return DB::transaction(function () use ($id, $user) {

            $requestData = StorageRequest::whereKey($id)
                ->lockForUpdate()
                ->first();

            if (!$requestData) {
                return response()->json([
                    'success' => false,
                    'message' => 'Pemesanan tidak ditemukan.'
                ], 404);
            }

            if ((int) $requestData->user_id !== (int) $user->id) {
                return response()->json([
                    'success' => false,
                    'message' => 'Kamu tidak memiliki hak untuk membatalkan pemesanan ini.'
                ], 403);
            }

            if ($requestData->status !== 'pending') {
                return response()->json([
                    'success' => false,
                    'message' => 'Pemesanan hanya dapat dibatalkan ketika menunggu pembayaran.'
                ], 422);
            }

            $slot = StorageSlot::whereKey(
                $requestData->storage_slot_id
            )->lockForUpdate()->first();

            if (!$slot) {
                return response()->json([
                    'success' => false,
                    'message' => 'Slot penyimpanan tidak ditemukan.'
                ], 404);
            }

            $requestData->status = 'cancelled';
            $requestData->save();

            return response()->json([
                'success' => true,
                'message' => 'Pemesanan berhasil dibatalkan. Kapasitas periode tersebut tersedia kembali.',
                'data' => $requestData
            ]);
        });
    }

    // ==========================================
    // PERUBAHAN STATUS OLEH PENYEDIA
    // ==========================================

    public function updateStatus(Request $request, $id)
    {
        $user = $request->user();

        $validated = $request->validate([
            'status' => 'required|in:checked_in,checked_out'
        ]);

        return DB::transaction(function () use ($validated, $id, $user) {

            $requestData = StorageRequest::whereKey($id)
                ->lockForUpdate()
                ->first();

            if (!$requestData) {
                return response()->json([
                    'success' => false,
                    'message' => 'Pemesanan tidak ditemukan.'
                ], 404);
            }

            $place = StoragePlace::find(
                $requestData->storage_place_id
            );

            if (!$place || (int) $place->user_id !== (int) $user->id) {
                return response()->json([
                    'success' => false,
                    'message' => 'Kamu tidak memiliki hak untuk mengelola pemesanan ini.'
                ], 403);
            }

            $slot = StorageSlot::whereKey(
                $requestData->storage_slot_id
            )->lockForUpdate()->first();

            if (!$slot) {
                return response()->json([
                    'success' => false,
                    'message' => 'Slot penyimpanan tidak ditemukan.'
                ], 404);
            }

            // Mengatur perubahan status yang diperbolehkan
            // Persetujuan dilakukan otomatis oleh PaymentController
            // setelah pembayaran berhasil. Penyedia hanya check-in/check-out.
            $allowedTransitions = [
                'approved' => ['checked_in'],
                'checked_in' => ['checked_out'],
            ];

            $currentStatus = $requestData->status;
            $newStatus = $validated['status'];

            if (
                !isset($allowedTransitions[$currentStatus]) ||
                !in_array($newStatus, $allowedTransitions[$currentStatus], true)
            ) {
                return response()->json([
                    'success' => false,
                    'message' => 'Perubahan status pemesanan tidak diizinkan.'
                ], 422);
            }

            // Menyimpan perubahan status
            $requestData->status = $newStatus;
            $requestData->save();

            $message = match ($newStatus) {
                'checked_in' => 'Barang berhasil dititipkan.',
                'checked_out' => 'Barang berhasil diambil. Kapasitas periode tersebut tersedia kembali.',
            };

            return response()->json([
                'success' => true,
                'message' => $message,
                'data' => $requestData->load([
                    'user',
                    'storagePlace',
                    'storageSlot',
                    'payment'
                ])
            ]);
        });
    }

    // ==========================================
    // PEMESANAN MASUK PENYEDIA
    // ==========================================

    public function incomingRequests(Request $request, $userId)
    {
        $user = $request->user();

        $requests = StorageRequest::with([
            'user',
            'storagePlace',
            'storageSlot',
            'payment'
        ])
        ->whereHas('storagePlace', function ($query) use ($user) {
            $query->where('user_id', $user->id);
        })
        ->latest()
        ->get();

        return response()->json([
            'success' => true,
            'message' => 'Data pemesanan masuk berhasil diambil.',
            'data' => $requests
        ]);
    }

    // ==========================================
    // RIWAYAT PEMESANAN PELANGGAN
    // ==========================================

    public function myRequests(Request $request, $userId)
    {
        $user = $request->user();

        $requests = StorageRequest::with([
            'user',
            'storagePlace',
            'storageSlot',
            'payment'
        ])
        ->where('user_id', $user->id)
        ->latest()
        ->get();

        return response()->json([
            'success' => true,
            'message' => 'Riwayat pemesanan berhasil diambil.',
            'data' => $requests
        ]);
    }

    // ==========================================
    // RIWAYAT PENYEWAAN PENYEDIA
    // ==========================================

    public function ownerHistory(Request $request, $userId)
    {
        $user = $request->user();

        $requests = StorageRequest::with([
            'user',
            'storagePlace',
            'storageSlot',
            'payment'
        ])
        ->whereHas('storagePlace', function ($query) use ($user) {
            $query->where('user_id', $user->id);
        })
        ->latest()
        ->get();

        return response()->json([
            'success' => true,
            'message' => 'Riwayat penyewaan berhasil diambil.',
            'data' => $requests
        ]);
    }

    // ==========================================
    // OTOMATIS MENYELESAIKAN PENITIPAN KEDALUWARSA
    // ==========================================

    /**
     * Otomatis menyelesaikan penitipan yang sudah melewati tanggal akhir.
     */
    public function completeExpiredRequests()
    {
        $updated = StorageRequest::where('status', 'checked_in')
            ->whereDate('end_date', '<', Carbon::today())
            ->update([
                'status' => 'checked_out',
                'updated_at' => now(),
            ]);

        return response()->json([
            'success' => true,
            'message' => 'Penitipan yang sudah melewati tanggal akhir berhasil diselesaikan.',
            'total_updated' => $updated,
        ]);
    }

}
