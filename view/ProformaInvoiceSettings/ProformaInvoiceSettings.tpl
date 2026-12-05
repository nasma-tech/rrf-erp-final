{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}

<div class="app-content content">
    <div class="content-overlay"></div>
    <div class="content-wrapper">
        {$flashMessageHelper->formCallBack()}
        <div class="row">
            <div class="col-md-12">
                <div class="card">
                    <div class="card-header">
                        <h4 class="card-title">لیست {$pluralName}</h4>
                        <div class="heading-elements">
                            {$buttonHelper->refreshAndAddButton({$singleName})}
                        </div>
                    </div>
                    <div class="card-content">
                        <div class="card-body">
                            <table class="table tableDataShow text-center"
                                   style="background-color: #fff;border-radius: 5px;">
                                <thead class="thead-dark">
                                <tr class="text-center">
                                    <th class="border">#</th>
                                    <th class="border">عنوان برند</th>
                                    <th class="border">کاربر</th>
                                    <th class="border">زمان ثبت </th>
                                    <th class="border">آخرین بروزرسانی</th>
                                    <th class="border">عملیات</th>
                                </tr>
                                </thead>
                                <tbody>
                                {foreach $list as $item}
                                    <tr>
                                        <td class="border">{counter}</td>
                                        <td class="border">{$item.brandData.label}</td>
                                        <td class="border">{$item.userData.full_name}</td>
                                        <td class="border">{jdate("Y/m/d",strtotime($item.created_at))}</td>
                                        <td class="border">{jdate("Y/m/d",strtotime($item.updated_at))}</td>
                                        <td class="border">
                                            <a href="/ProformaInvoiceSettings/editIndex/{$item['id']}" class="btn btn-sm btn-primary"><i class="bx bx-edit"></i></a></td>
                                    </tr>
                                {/foreach}
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>


{include 'sections/footer.tpl'}