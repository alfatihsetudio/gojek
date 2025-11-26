<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Ride extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'driver_id',
        'pickup_address',
        'pickup_lat',
        'pickup_lng',
        'dest_address',
        'dest_lat',
        'dest_lng',
        'distance_km',
        'duration_min',
        'price',
        'status',
        'payment_method',
    ];

    protected $casts = [
        'pickup_lat' => 'float',
        'pickup_lng' => 'float',
        'dest_lat' => 'float',
        'dest_lng' => 'float',
        'distance_km' => 'float',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function driver()
    {
        return $this->belongsTo(Driver::class);
    }

    public function statuses()
    {
        return $this->hasMany(RideStatusHistory::class);
    }

    public function rating()
    {
        return $this->hasOne(RideRating::class);
    }
}
