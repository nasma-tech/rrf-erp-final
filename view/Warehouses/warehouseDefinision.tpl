<div class="col-md-12 row">
    <div class="col-md-3">
        <label for="ware_house_name">عنوان انبار</label>
        <input class="form-control" type="text" name="ware_house_name" id="ware_house_name" required value="{$getData->ware_house_name|default:''}">
    </div>
    <div class="col-md-3">
        <label for="warehouse_brand_ids">برند</label>

        <select name="warehouse_brand_ids[]" required class="form-control select2" multiple id="warehouse_brand_ids">

            {foreach $brands As $data}
                <option value="{$data['id']}" {if in_array($data['id'],json_decode($getData->warehouse_brand_ids|default:"[]")|default:"")}selected{/if}>{$data['label']}</option>
            {/foreach}
        </select>
    </div>
    <div class="col-md-3">
        <label for="warehouse_type_id">نوع انبار</label>
        <select name="warehouse_type_id" required class="form-control select2" id="warehouse_type_id">
            <option disabled selected>لطفا یک مورد را انتخاب کنید</option>
            {foreach $warehouseType As $data}
                <option value="{$data['id']}" {if $getData->warehouse_type_id|default:'' == $data['id']}selected{/if}>{$data['label']}</option>
            {/foreach}
        </select>
    </div>
    <div class="col-md-3">
        <label for="warehouse_usage_id">کاربرد انبار</label>
        <select name="warehouse_usage_id" class="form-control select2" id="warehouse_usage_id">
            <option disabled selected>لطفا یک مورد را انتخاب کنید</option>
            {foreach $warehouseUsageTypes As $data}
                <option value="{$data['id']}" {if $getData->warehouse_usage_id|default:'' == $data['id']}selected{/if}>{$data['label']}</option>
            {/foreach}
        </select>
    </div>
</div>