<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasOne;

class StorageRequest extends Model
{
    protected $fillable = [
        'user_id',
        'storage_place_id',
        'storage_slot_id',
        'request_code',
        'item_name',
        'item_category',
        'item_description',
        'quantity',
        'estimated_weight',
        'photo_path',
        'special_notes',
        'start_date',
        'end_date',
        'delivery_method',
        'pickup_address',
        'pickup_latitude',
        'pickup_longitude',
        'distance_km',
        'delivery_fee',
        'total_price',
        'status',
    ];

    protected function casts(): array
    {
        return [
            'estimated_weight' => 'decimal:2',
            'quantity' => 'integer',
            'start_date' => 'date',
            'end_date' => 'date',
            'pickup_latitude' => 'decimal:7',
            'pickup_longitude' => 'decimal:7',
            'distance_km' => 'decimal:2',
            'delivery_fee' => 'integer',
            'total_price' => 'integer',
        ];
    }

    public function payment(): HasOne
    {
        return $this->hasOne(Payment::class);
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function storagePlace(): BelongsTo
    {
        return $this->belongsTo(StoragePlace::class);
    }

    public function storageSlot(): BelongsTo
    {
        return $this->belongsTo(StorageSlot::class);
    }
}
