<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class RideStatusHistory extends Model
{
    use HasFactory;

    protected $fillable = [
        'ride_id',
        'status',
    ];

    public $timestamps = ['created_at'];
    const UPDATED_AT = null;

    public function ride()
    {
        return $this->belongsTo(Ride::class);
    }
}
