<?php

namespace App\Http\Controllers;

use App\Models\Driver;
use App\Models\Ride;
use App\Models\RideRating;
use App\Models\RideStatusHistory;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class RideController extends Controller
{
    private function calculateEstimate(float $pickupLat, float $pickupLng, float $destLat, float $destLng): array
    {
        // Perhitungan jarak kasar (bukan super akurat, tapi cukup buat demo).
        $earthRadiusKm = 6371;

        $dLat = deg2rad($destLat - $pickupLat);
        $dLng = deg2rad($destLng - $pickupLng);

        $a = sin($dLat / 2) * sin($dLat / 2) +
            cos(deg2rad($pickupLat)) * cos(deg2rad($destLat)) *
            sin($dLng / 2) * sin($dLng / 2);

        $c = 2 * atan2(sqrt($a), sqrt(1 - $a));
        $distanceKm = max(1, $earthRadiusKm * $c); // minimal 1 km

        $durationMin = (int) max(5, round($distanceKm / 25 * 60)); // asumsi 25km/jam
        $baseFare = 5000;
        $perKm = 2500;
        $price = (int) (round($baseFare + $perKm * $distanceKm, -2)); // dibulatkan ke ratusan

        return [
            'distance_km'    => round($distanceKm, 1),
            'duration_min'   => $durationMin,
            'estimated_price'=> $price,
        ];
    }

    public function estimate(Request $request)
    {
        $data = $request->validate([
            'pickup_address' => 'required|string',
            'pickup_lat'     => 'required|numeric',
            'pickup_lng'     => 'required|numeric',
            'dest_address'   => 'required|string',
            'dest_lat'       => 'required|numeric',
            'dest_lng'       => 'required|numeric',
        ]);

        $estimate = $this->calculateEstimate(
            (float) $data['pickup_lat'],
            (float) $data['pickup_lng'],
            (float) $data['dest_lat'],
            (float) $data['dest_lng'],
        );

        return response()->json($estimate);
    }

    public function store(Request $request)
    {
        $user = $request->user();

        $data = $request->validate([
            'pickup_address' => 'required|string',
            'pickup_lat'     => 'required|numeric',
            'pickup_lng'     => 'required|numeric',
            'dest_address'   => 'required|string',
            'dest_lat'       => 'required|numeric',
            'dest_lng'       => 'required|numeric',
            'payment_method' => ['required', Rule::in(['gopay', 'cash'])],
        ]);

        $estimate = $this->calculateEstimate(
            (float) $data['pickup_lat'],
            (float) $data['pickup_lng'],
            (float) $data['dest_lat'],
            (float) $data['dest_lng'],
        );

        $ride = Ride::create([
            'user_id'        => $user->id,
            'pickup_address' => $data['pickup_address'],
            'pickup_lat'     => $data['pickup_lat'],
            'pickup_lng'     => $data['pickup_lng'],
            'dest_address'   => $data['dest_address'],
            'dest_lat'       => $data['dest_lat'],
            'dest_lng'       => $data['dest_lng'],
            'distance_km'    => $estimate['distance_km'],
            'duration_min'   => $estimate['duration_min'],
            'price'          => $estimate['estimated_price'],
            'status'         => 'SEARCHING_DRIVER',
            'payment_method' => $data['payment_method'],
        ]);

        RideStatusHistory::create([
            'ride_id' => $ride->id,
            'status'  => $ride->status,
        ]);

        return response()->json($ride, 201);
    }

    public function index(Request $request)
    {
        $user = $request->user();

        $rides = Ride::where('user_id', $user->id)
            ->orderByDesc('id')
            ->get();

        return response()->json([
            'data' => $rides,
        ]);
    }

    public function show(Request $request, $id)
    {
        $user = $request->user();

        $ride = Ride::where('user_id', $user->id)->findOrFail($id);

        return response()->json($ride);
    }

    public function updateStatus(Request $request, $id)
    {
        $data = $request->validate([
            'status' => [
                'required',
                Rule::in([
                    'SEARCHING_DRIVER',
                    'DRIVER_ON_THE_WAY',
                    'ON_TRIP',
                    'COMPLETED',
                    'CANCELLED',
                ]),
            ],
        ]);

        $ride = Ride::findOrFail($id);
        $ride->status = $data['status'];

        // assign driver ketika status DRIVER_ON_THE_WAY dan belum ada driver
        if ($ride->status === 'DRIVER_ON_THE_WAY' && !$ride->driver_id) {
            $driver = Driver::inRandomOrder()->first();
            if ($driver) {
                $ride->driver_id = $driver->id;
            }
        }

        $ride->save();

        RideStatusHistory::create([
            'ride_id' => $ride->id,
            'status'  => $ride->status,
        ]);

        return response()->json($ride);
    }

    public function rate(Request $request, $id)
    {
        $user = $request->user();

        $ride = Ride::where('user_id', $user->id)->findOrFail($id);

        $data = $request->validate([
            'rating'  => 'required|numeric|min:1|max:5',
            'comment' => 'nullable|string|max:1000',
        ]);

        $rating = RideRating::updateOrCreate(
            ['ride_id' => $ride->id],
            $data
        );

        return response()->json($rating, 201);
    }
}
