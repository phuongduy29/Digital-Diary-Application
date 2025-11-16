<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up()
    {
        Schema::table('users', function (Blueprint $table) {
            // Chuyển avatar từ VARCHAR(255) sang LONGTEXT (đa dụng nhất)
            $table->longText('avatar')->nullable()->change();
        });
    }

    public function down()
    {
        Schema::table('users', function (Blueprint $table) {
            // Nếu rollback, bạn có thể quay về varchar(255) (có thể mất dữ liệu)
            $table->string('avatar', 255)->nullable()->change();
        });
    }
};
