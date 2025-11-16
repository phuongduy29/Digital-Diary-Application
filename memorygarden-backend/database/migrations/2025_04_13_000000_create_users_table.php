<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up()
    {
        Schema::create('users', function (Blueprint $table) {
            $table->id(); // Tự động cột id AUTO_INCREMENT
            $table->string('username');
            $table->string('mail');
            $table->string('password');
            $table->string('fullname');
            $table->enum('status', ['active', 'banned', 'pending'])->default('active');
            $table->date('date')->nullable();
            $table->string('avatar')->nullable();
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('users');
    }
};
