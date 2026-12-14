<?php

namespace App\Http\Controllers;

use App\Models\StoragePlace;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;

class CourierController extends Controller
{
    public function estimate(Request $request)
    {
        // Validasi data GPS pelanggan dan ID tempat
        $validated = $request->validate([
            'storage_place_id' => 'required|integer|exists:storage_places,id',
            'customer_latitude' => 'required|numeric|between:-90,90',
            'customer_longitude' => 'required|numeric|between:-180,180',
        ]);

        // Ambil tempat penyimpanan dari database
        $place = StoragePlace::where('id', $validated['storage_place_id'])
            ->where('status', 'active')
            ->first();

        if (!$place) {
            return response()->json([
                'success' => false,
                'message' => 'Tempat penyimpanan tidak aktif atau tidak ditemukan.',
            ], 404);
        }

        // Pastikan koordinat tempat tersedia
        if ($place->latitude === null || $place->longitude === null) {
            return response()->json([
                'success' => false,
                'message' => 'Koordinat tempat penyimpanan belum diatur.',
            ], 422);
        }

        try {
            // OSRM menggunakan urutan longitude,latitude
            $url = 'https://router.project-osrm.org/route/v1/driving/'
                . $validated['customer_longitude'] . ','
                . $validated['customer_latitude'] . ';'
                . $place->longitude . ','
                . $place->latitude;

            $response = Http::timeout(20)->get($url, [
                'overview' => 'false',
                'alternatives' => 'false',
                'steps' => 'false',
            ]);

            if (!$response->successful()) {
                return response()->json([
                    'success' => false,
                    'message' => 'Layanan perhitungan rute sedang tidak tersedia.',
                ], 502);
            }

            $result = $response->json();

            if (
                ($result['code'] ?? '') !== 'Ok' ||
                empty($result['routes'])
            ) {
                return response()->json([
                    'success' => false,
                    'message' => 'Rute perjalanan tidak ditemukan.',
                ], 422);
            }

            // Jarak rute asli dalam kilometer
            $distanceMeters = $result['routes'][0]['distance'];
            $distanceKm = $distanceMeters / 1000;

            // Estimasi waktu perjalanan dalam menit
            $durationMinutes = (int) ceil(
                $result['routes'][0]['duration'] / 60
            );

            // Perhitungan tarif kurir
            if ($distanceKm <= 5) {
                $deliveryFee = 0;
            } else {
                $extraKm = (int) ceil($distanceKm - 5);

                $deliveryFee = 13000 + (($extraKm - 1) * 3000);
            }

            return response()->json([
                'success' => true,
                'message' => 'Jarak dan ongkir berhasil dihitung.',
                'data' => [
                    'storage_place_id' => $place->id,
                    'storage_place_name' => $place->name,
                    'distance_km' => round($distanceKm, 2),
                    'duration_minutes' => $durationMinutes,
                    'delivery_fee' => $deliveryFee,
                    'distance_source' => 'OSRM',
                    'tariff' => [
                        'free_distance_km' => 5,
                        'first_paid_km' => 13000,
                        'additional_km' => 3000,
                    ],
                ],
            ]);
        } catch (\Throwable $e) {
            report($e);

            return response()->json([
                'success' => false,
                'message' => 'Gagal menghitung rute. Silakan coba kembali.',
            ], 500);
        }
    }
}
