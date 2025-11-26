<?php

namespace Database\Seeders;

use App\Models\Service;
use Illuminate\Database\Seeder;

class ServiceSeeder extends Seeder
{
    public function run(): void
    {
        $data = [
            ['code' => 'goride', 'name' => 'GoRide', 'icon_url' => null, 'active' => true],
            ['code' => 'gocar',  'name' => 'GoCar',  'icon_url' => null, 'active' => false],
            ['code' => 'gofood', 'name' => 'GoFood', 'icon_url' => null, 'active' => false],
            ['code' => 'gopulsa', 'name' => 'GoPulsa', 'icon_url' => null, 'active' => false],
            ['code' => 'gobills', 'name' => 'GoTagihan', 'icon_url' => null, 'active' => false],
        ];

        foreach ($data as $item) {
            Service::updateOrCreate(
                ['code' => $item['code']],
                $item
            );
        }
    }
}
