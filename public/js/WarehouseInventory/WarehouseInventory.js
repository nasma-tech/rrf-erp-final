$(function () {

    dataTable("#warehouseInventoryTable", "Bfrtip", true, true, true, [
        [1, 'asc'],
        [2, 'asc'],
        [5, 'asc']
    ]);

    dataTable("#warehouseInventorySummaryTable", "Bfrtip", true, true, true, [
        [1, 'asc'],
        [2, 'asc']
    ]);

});