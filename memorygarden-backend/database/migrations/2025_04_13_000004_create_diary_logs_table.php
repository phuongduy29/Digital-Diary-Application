<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up()
    {
        Schema::create('diary_logs', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('id_diary');
            $table->dateTime('date_create')->nullable();
            $table->dateTime('date_update')->nullable();
            $table->text('value_diary')->nullable();
            $table->timestamps();

            $table->foreign('id_diary')->references('id')->on('diaries')->onDelete('cascade');
        });
    }

    public function down()
    {
        Schema::dropIfExists('diary_logs');
    }
};
