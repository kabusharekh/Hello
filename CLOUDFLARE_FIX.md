# Fix: Nextcloud 524 Timeout on Large File Uploads via Cloudflare

## Root Cause

HTTP **524** is a Cloudflare-specific error: Cloudflare connected to your origin
but the origin didn't respond within Cloudflare's proxy timeout (~100s by default).
Large video/photo uploads exceed this limit and fail.

## Solutions (apply one or more)

### Option 1: Disable Cloudflare Proxy for Nextcloud subdomain (Simplest)

In Cloudflare DNS settings, click the orange cloud icon next to
`nextcloud.khalilabusharekh.com` to turn it grey (DNS only).

- Pros: Eliminates Cloudflare timeouts entirely for uploads
- Cons: Loses Cloudflare DDoS/CDN benefits for Nextcloud

### Option 2: Increase Cloudflare Proxy Timeout (Cloudflare Dashboard)

Cloudflare Dashboard → Your domain → Network → **Proxy Read Timeout**
Set to `300` seconds (requires Pro plan or higher).

### Option 3: Fix Origin Server Timeouts (Apply regardless)

Apply the included config files to your server:

**Nginx** (`nginx/nextcloud.conf`):
```
proxy_read_timeout    300s;
proxy_send_timeout    300s;
client_body_timeout   300s;
client_max_body_size  10G;
fastcgi_read_timeout  300s;
proxy_buffering       off;
proxy_request_buffering off;
```

Copy to `/etc/nginx/sites-available/nextcloud` and reload:
```bash
sudo ln -s /etc/nginx/sites-available/nextcloud /etc/nginx/sites-enabled/
sudo nginx -t && sudo systemctl reload nginx
```

**PHP-FPM** (`php/php-fpm-nextcloud.ini`):
```bash
sudo cp php/php-fpm-nextcloud.ini /etc/php/8.x/fpm/conf.d/99-nextcloud.ini
sudo systemctl restart php8.x-fpm
```

### Option 4: Nextcloud Chunked Uploads

Nextcloud's mobile app supports chunked uploads but may need a config tweak.
In `config/config.php` add:
```php
'bulkupload.enabled' => true,
```

## Recommended Approach

Apply **Option 3** (nginx + PHP fixes) first — this is required regardless.
Then either use **Option 1** (grey-cloud DNS) for simplicity or **Option 2**
if you need Cloudflare's proxy features.
