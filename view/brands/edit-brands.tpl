{include 'sections/header.tpl'}
{include 'sections/top-bar.tpl'}
{include 'sections/side-menu.tpl'}

<div class="app-content content">
    <div class="content-wrapper">
        {$flashMessageHelper->formCallBack()}

        <div class="row justify-content-center">
            <div class="col-md-12">
                <div class="card">
                    <div class="card-header">
                        <h4 class="card-title" style="float: right">ویرایش {$singleName}</h4>
                        {$buttonHelper->refreshAndBackButton()}
                    </div>
                    <hr>

                    <div class="card-content">
                        <div class="card-body d-flex justify-content-center">
                            <form action="/brands/edit/{$getData['id']}" method="post"
                                  enctype="multipart/form-data"
                                  style="width: 100%; max-width: 900px;">

                                {$csrf->csrfTokenInput()}

                                <div class="row justify-content-center">

                                    <div class="col-md-6 mb-1">
                                        <label>عنوان</label>
                                        <input type="text" class="form-control" name="label"
                                               required value="{$getData['label']}">
                                    </div>

                                    <div class="col-md-4 mb-1">
                                        <label for="userPricePercent">درصد قیمت مصرف کننده</label>
                                        <div class="input-group">
                                            <input type="text" class="form-control"
                                                   name="customerPricePercent"
                                                   required id="customerPricePercent"
                                                   value="{$getData['customerPricePercent']}">
                                            <button type="button" class="btn btn-sm btn-primary">
                                                <strong>%</strong>
                                            </button>
                                        </div>
                                    </div>

                                    <div class="col-md-10 mt-1">
                                        <label>لوگو مد نظر</label>
                                        <div class="input-group">
                                            <input type="file" class="form-control"
                                                   name="logo_address" id="fileInput">
                                            <button type="button" class="btn btn-sm btn-primary viewFile">
                                                <i class="bx bx-file"></i>
                                            </button>
                                        </div>
                                    </div>

                                </div>

                                <div class="d-flex justify-content-center mt-2">
                                    <button type="submit" class="btn btn-sm btn-primary glow">
                                        ویرایش {$singleName}
                                    </button>
                                </div>

                            </form>
                        </div>
                    </div>

                </div>
            </div>
        </div>
    </div>
</div>

{include 'sections/footer.tpl'}