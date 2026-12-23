#!/usr/bin

binary_file_name="$(ruby "$THIS_SCRIPT_DIR/file_name_extractor.rb" "$bitrise_ipa_path")" || exit 1

presign_response="$(curl -G "$APPALOOSA_SERVER_V2/upload_services/presign_form" \
    --data-urlencode "store_id=$store_id" \
    --data-urlencode "api_key=$appaloosa_api_key" \
    --data-urlencode "group_ids=$group_ids" \
    --data-urlencode "file=$binary_file_name")"

presign_error="$(printf '%s' "$presign_response" | ruby "$THIS_SCRIPT_DIR/json_reader.rb" errors)"
if [[ -n "$presign_error" ]];then
  echo "ERROR: $presign_error"
  exit 1
fi

upload_url="$(printf '%s' "$presign_response" | ruby "$THIS_SCRIPT_DIR/json_reader.rb" s3_sign | base64 --decode)"
path="$(printf '%s' "$presign_response" | ruby "$THIS_SCRIPT_DIR/json_reader.rb" path)"

if [[ -z "$upload_url" ]];then
  echo 'A problem has occurred, check these params: api_key, store_id, group_ids'
  exit 1
fi

if ! curl --fail -T "$bitrise_ipa_path" "$upload_url";then
  echo 'ERROR: The upload of the binary failed'
  exit 1
fi
