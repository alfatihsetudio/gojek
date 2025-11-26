<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('rides', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('driver_id')->nullable()->constrained()->nullOnDelete();
            $table->string('pickup_address');
            $table->double('pickup_lat');
            $table->double('pickup_lng');
            $table->string('dest_address');
            $table->double('dest_lat');
            $table->double('dest_lng');
            $table->double('distance_km')->default(0);
            $table->integer('duration_min')->default(0);
            $table->integer('price')->default(0);
            $table->string('status'); // SEARCHING_DRIVER, DRIVER_ON_THE_WAY, ON_TRIP, COMPLETED, CANCELLED
            $table->string('payment_method'); // gopay, cash
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('rides');
    }
};
