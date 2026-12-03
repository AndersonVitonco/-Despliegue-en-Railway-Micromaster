<?php

/**
 * Seed the database with the MicroMaster demo dataset only when it is empty,
 * and guarantee that a working administrator account always exists.
 *
 * Runs from the container entrypoint after `php artisan migrate --force`.
 */

require __DIR__ . '/../vendor/autoload.php';

$app = require __DIR__ . '/../bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use App\Models\User;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Hash;

$total = User::query()->count();

if ($total === 0) {
    fwrite(STDOUT, "[seed] Empty database detected, running DatabaseSeeder...\n");

    try {
        Artisan::call('db:seed', ['--force' => true]);
        fwrite(STDOUT, Artisan::output());
    } catch (Throwable $e) {
        fwrite(STDERR, "[seed] DatabaseSeeder failed: " . $e->getMessage() . "\n");
        fwrite(STDERR, $e->getTraceAsString() . "\n");
    }
} else {
    fwrite(STDOUT, "[seed] Database already has {$total} users, skipping demo seed.\n");
}

$admin = User::query()->where('email', 'admin@micromaster.com')->first();

if ($admin === null) {
    User::create([
        'name' => 'Administrador MicroMaster',
        'email' => 'admin@micromaster.com',
        'password' => Hash::make('AdminMaster2026!'),
        'role' => User::ROLE_ADMINISTRADOR,
        'status' => User::STATUS_ACTIVE,
        'is_active' => true,
        'approved_at' => now(),
        'warehouse_site' => 'Planta Principal Popayan',
        'employee_code' => 'MM-ADM-001',
    ]);

    fwrite(STDOUT, "[seed] Admin account created (admin@micromaster.com).\n");
} else {
    fwrite(STDOUT, "[seed] Admin account present.\n");
}
