
<?php

use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schedule;
use App\Models\StorageRequest;
use Carbon\Carbon;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

/*
|--------------------------------------------------------------------------
| OTOMATIS MENYELESAIKAN PENITIPAN
|--------------------------------------------------------------------------
| Jika tanggal akhir penitipan sudah lewat dan status masih checked_in,
| sistem otomatis mengubah status menjadi checked_out.
| Data riwayat tetap tersimpan di database.
*/

Schedule::call(function () {
    StorageRequest::whereIn('status', ['approved', 'checked_in'])
        ->whereDate('end_date', '<', Carbon::today())
        ->update([
            'status' => 'checked_out',
            'updated_at' => now(),
        ]);
})->everyMinute()->name('selesaikan-penitipan-kedaluwarsa');
