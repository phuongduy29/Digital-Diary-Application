<?php

namespace App\Auth;

use Illuminate\Auth\Passwords\DatabaseTokenRepository;
use Illuminate\Contracts\Hashing\Hasher as HasherContract;

class MailTokenRepository extends DatabaseTokenRepository
{
    /**
     * Override cột lookup từ 'email' thành 'mail'
     */
    protected function getColumn()
    {
        return 'mail';
    }

    /**
     * Xây dựng 1 instance giống y DatabaseTokenRepository gốc
     */
    public function __construct(
        HasherContract $hasher,
        $connection,
        $table,
        $hashKey,
        $expires
    ) {
        parent::__construct($hasher, $connection, $table, $hashKey, $expires);
    }
}
