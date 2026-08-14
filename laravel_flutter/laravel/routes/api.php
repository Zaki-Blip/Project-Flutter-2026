<?php
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\ProductController;

Route::get('/test',function(){
    return response()->json([
        'message'=>'API Berhasil'
    ]);
});
Route::apiResource('products',ProductController::class);