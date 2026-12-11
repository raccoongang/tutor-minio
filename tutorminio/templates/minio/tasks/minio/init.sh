mc config host add minio http://minio:9000 {{ OPENEDX_AWS_ACCESS_KEY }} {{ OPENEDX_AWS_SECRET_ACCESS_KEY }} --api s3v4
mc mb --ignore-existing minio/{{ MINIO_BUCKET_NAME }} minio/{{ MINIO_FILE_UPLOAD_BUCKET_NAME }} minio/{{ MINIO_VIDEO_UPLOAD_BUCKET_NAME }} minio/{{ MINIO_GRADES_BUCKET_NAME }} minio/{{ MINIO_OPENEDX_LEARNING_BUCKET_NAME }}

# Grant anonymous users s3:GetObject only: they can read an object by its name, but not list
# the bucket or upload, overwrite or delete. The `public` preset allows all of that, and
# `download` still allows listing. `set-json` replaces the whole bucket policy, so a re-run
# resets an existing bucket. The other buckets get no anonymous policy and stay private.
set_anonymous_read_only() {
    cat > /tmp/anonymous-read-only.json <<POLICY
{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Principal":{"AWS":["*"]},"Action":["s3:GetObject"],"Resource":["arn:aws:s3:::$1/*"]}]}
POLICY
    mc anonymous set-json /tmp/anonymous-read-only.json "minio/$1"
}

{% if MINIO_GATEWAY != "azure" %}
# Common bucket: browsers load forum and profile images from it
set_anonymous_read_only {{ MINIO_BUCKET_NAME }}
{% else %}
echo "⚠️  It is your responsibility to allow anonymous read of objects only (not listing) in the '{{ MINIO_BUCKET_NAME }}' bucket on Azure."
{% endif %}

# discovery bucket
{% if MINIO_DISCOVERY_BUCKET_NAME %}
mc mb --ignore-existing minio/{{ MINIO_DISCOVERY_BUCKET_NAME }}
{% if MINIO_GATEWAY != "azure" %}
# Discovery media
set_anonymous_read_only {{ MINIO_DISCOVERY_BUCKET_NAME }}
{% else %}
echo "⚠️  It is your responsibility to allow anonymous read of objects only (not listing) in the '{{ MINIO_DISCOVERY_BUCKET_NAME }}' bucket on Azure."
{% endif %}
{% endif %}
