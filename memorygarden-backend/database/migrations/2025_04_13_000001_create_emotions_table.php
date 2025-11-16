<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up()
    {
        Schema::create('emotions', function (Blueprint $table) {
            $table->id();
            $table->string('name')->unique();
            $table->timestamps();
            $table->string('color')->nullable();
            $table->string('icon')->nullable();
        });
    }

    public function down()
    {
        Schema::dropIfExists('emotions');
    }
};
