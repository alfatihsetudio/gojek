<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Driver extends Model
{
    use HasFactory;

    protected $fillable = [
        'name',
        'vehicle_type',
        'plate_number',
        'rating',
    ];

    protected $casts = [
        'rating' => 'float',
    ];
}
