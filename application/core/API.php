<?php

use App\Models\ProductModel\ProductModel;

global $router;

$router->mount('/webApi(/.*)?', function () use ($router) {
    $router->get('/products', function () {

        $products = ProductModel::query()
            ->select([
                'id',
                'serial_number',
                'label',
                'measurement_unit_id'
            ])
            ->with([
                'measurementUnit:id,label',
                'productChildren:id,product_id,serial_number,label,unit_id,convert_ratio',
                'productChildren.measurementUnit:id,label'
            ])
            ->get();

        $output = [];

        foreach ($products as $product) {
            $packagings = [
                [
                    'product_id' => $product->id,
                    'product_child_id' => null,
                    'serial_number' => $product->serial_number,
                    'label' => $product->label,
                    'unit_id' => $product->measurement_unit_id,
                    'unit_label' => $product->measurementUnit?->label,
                    'convert_ratio' => 1,
                    'is_base' => true
                ]
            ];

            foreach ($product->productChildren as $child) {
                $packagings[] = [
                    'product_id' => $product->id,
                    'product_child_id' => $child->id,
                    'serial_number' => $child->serial_number,
                    'label' => $child->label,
                    'unit_id' => $child->unit_id,
                    'unit_label' => $child->measurementUnit?->label,
                    'convert_ratio' => (float)$child->convert_ratio,
                    'is_base' => false
                ];
            }

            $output[] = [
                'id' => $product->id,
                'serial_number' => $product->serial_number,
                'label' => $product->label,
                'packagings' => $packagings
            ];
        }

        header('Content-Type: application/json; charset=utf-8');

        echo json_encode($output, JSON_UNESCAPED_UNICODE);
    });
});