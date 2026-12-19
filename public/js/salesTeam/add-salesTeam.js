$(function () {
    $('.addFormAjax').on('click', function () {
        document.getElementById("jsonOutput").value = OrgChartModel.toJSON(window.__orgChartDiagram);
    });
    // addForm('mainForm', 'addTeam', 'addSuccess', 'duplicate', 'حداقل یک کاربر در تیم دیگری عضو است.');
})