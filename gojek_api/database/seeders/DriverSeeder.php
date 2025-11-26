<?php

namespace Database\Seeders;

use App\Models\Driver;
use Illuminate\Database\Seeder;

class DriverSeeder extends Seeder
{
    public function run(): void
    {
        $drivers = [
            ['name' => 'Budi', 'vehicle_type' => 'Motor', 'plate_number' => 'B 1234 CD', 'rating' => 4.9],
            ['name' => 'Siti', 'vehicle_type' => 'Motor', 'plate_number' => 'B 5678 EF', 'rating' => 4.8],
            ['name' => 'Andi', 'vehicle_type' => 'Motor', 'plate_number' => 'B 9876 GH', 'rating' => 5.0],
        ];

        foreach ($drivers as $d) {
            Driver::updateOrCreate(
                ['plate_number' => $d['plate_number']],
                $d
            );
        }
    }
}
