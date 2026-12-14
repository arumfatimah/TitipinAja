
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('storage_requests', function (Blueprint $table) {
            $table->string('delivery_method')
                ->default('self');

            $table->text('pickup_address')->nullable();

            $table->decimal('pickup_latitude', 10, 7)->nullable();
            $table->decimal('pickup_longitude', 10, 7)->nullable();

            $table->decimal('distance_km', 8, 2)->nullable();

            $table->unsignedBigInteger('delivery_fee')
                ->default(0);
        });
    }

    public function down(): void
    {
        Schema::table('storage_requests', function (Blueprint $table) {
            $table->dropColumn([
                'delivery_method',
                'pickup_address',
                'pickup_latitude',
                'pickup_longitude',
                'distance_km',
                'delivery_fee',
            ]);
        });
    }
};
