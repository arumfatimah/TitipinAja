<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    // ==========================================
    // REGISTRASI PENGGUNA
    // ==========================================

    public function register(Request $request)
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|email|max:255|unique:users,email',
            'password' => 'required|string|min:8|confirmed',
            'role' => 'required|in:pelanggan,penyedia',
        ]);

        // Membuat akun pengguna baru
        $user = User::create([
            'name' => $validated['name'],
            'email' => $validated['email'],
            'password' => $validated['password'],
            'role' => $validated['role'],
        ]);

        // Membuat token autentikasi
        $token = $user->createToken(
            'titipinaja-mobile'
        )->plainTextToken;

        return response()->json([
            'success' => true,
            'message' => 'Registrasi berhasil.',
            'data' => [
                'user' => $user,
                'token' => $token,
                'token_type' => 'Bearer',
            ],
        ], 201);
    }


    // ==========================================
    // LOGIN PENGGUNA
    // ==========================================

    public function login(Request $request)
    {
        $validated = $request->validate([
            'email' => 'required|email',
            'password' => 'required|string',
        ]);

        // Mencari pengguna berdasarkan email
        $user = User::where(
            'email',
            $validated['email']
        )->first();

        // Memeriksa email dan password
        if (
            !$user ||
            !Hash::check(
                $validated['password'],
                $user->password
            )
        ) {
            return response()->json([
                'success' => false,
                'message' => 'Email atau password salah.',
            ], 401);
        }

        // Membuat token login
        $token = $user->createToken(
            'titipinaja-mobile'
        )->plainTextToken;

        return response()->json([
            'success' => true,
            'message' => 'Login berhasil.',
            'data' => [
                'user' => $user,
                'token' => $token,
                'token_type' => 'Bearer',
            ],
        ]);
    }


    // ==========================================
    // LOGOUT PENGGUNA
    // ==========================================

    public function logout(Request $request)
    {
        // Mengambil token yang sedang digunakan
        $currentToken = $request->user()->currentAccessToken();

        // Menghapus token aktif
        if ($currentToken) {
            $currentToken->delete();
        }

        return response()->json([
            'success' => true,
            'message' => 'Logout berhasil.',
        ]);
    }


    // ==========================================
    // MENGUBAH KATA SANDI PENGGUNA
    // ==========================================

    public function changePassword(Request $request)
    {
        // Validasi input
        $validated = $request->validate([
            'current_password' => 'required|string',
            'new_password' => [
                'required',
                'string',
                'min:8',
                'confirmed',
                'different:current_password',
            ],
        ], [
            'current_password.required' =>
                'Kata sandi saat ini wajib diisi.',

            'new_password.required' =>
                'Kata sandi baru wajib diisi.',

            'new_password.min' =>
                'Kata sandi baru minimal 8 karakter.',

            'new_password.confirmed' =>
                'Konfirmasi kata sandi baru tidak cocok.',

            'new_password.different' =>
                'Kata sandi baru harus berbeda dari kata sandi lama.',
        ]);

        // Mengambil pengguna yang sedang login
        $user = $request->user();

        // Memeriksa kata sandi lama
        if (!Hash::check(
            $validated['current_password'],
            $user->password
        )) {
            return response()->json([
                'success' => false,
                'message' => 'Kata sandi saat ini tidak sesuai.',
            ], 422);
        }

        // Mengubah kata sandi dengan hashing
        $user->password = Hash::make(
            $validated['new_password']
        );

        $user->save();

        return response()->json([
            'success' => true,
            'message' => 'Kata sandi berhasil diperbarui.',
        ], 200);
    }
}
