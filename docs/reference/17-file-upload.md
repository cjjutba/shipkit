# 17 — File Upload

> Drag+drop, progress, validation, signed URLs, S3 direct uploads, image processing.

**Pattern family:** File upload

---

## Purpose

File uploads done right: client validates first, server validates again, uploads go directly to object storage (not through your API), progress is shown, errors are clear.

---

## The Architecture

```
┌────────────────────────────────────────────────────────────┐
│  1. CLIENT VALIDATE                                        │
│     Type, size, count                                      │
│     ↓                                                      │
│  2. REQUEST UPLOAD URL                                     │
│     POST /api/v1/uploads/sign                              │
│     → { uploadUrl, fileId, expiresAt }                     │
│     ↓                                                      │
│  3. UPLOAD DIRECT TO S3                                    │
│     PUT to signed URL with progress events                 │
│     ↓                                                      │
│  4. CONFIRM UPLOAD                                         │
│     POST /api/v1/uploads/:fileId/confirm                   │
│     Server verifies object exists, scans, processes        │
│     ↓                                                      │
│  5. USE THE FILE                                           │
│     Reference fileId in entity (e.g., user.avatarFileId)   │
└────────────────────────────────────────────────────────────┘
```

The key: files NEVER pass through your API server. Saves bandwidth, scales infinitely, works for large files.

---

## Backend — Signed URL Endpoint

```typescript
// uploads.controller.ts
@Post('sign')
async sign(@Body() dto: SignUploadDto, @CurrentUser() user: AuthUser) {
  // Validate: type, max size
  if (!ALLOWED_TYPES.includes(dto.contentType)) {
    throw new BadRequestException('File type not allowed');
  }
  if (dto.size > MAX_SIZE) {
    throw new BadRequestException('File too large');
  }

  const fileId = nanoid();
  const key = `uploads/${user.organizationId}/${fileId}/${sanitize(dto.filename)}`;

  // Create a pending FileRecord (we'll confirm later)
  await db.fileRecord.create({
    data: {
      id: fileId, key, contentType: dto.contentType, size: dto.size,
      uploaderId: user.id, organizationId: user.organizationId,
      status: 'PENDING',
    },
  });

  const uploadUrl = await s3.getSignedUrl('putObject', {
    Bucket: env.S3_BUCKET,
    Key: key,
    ContentType: dto.contentType,
    Expires: 300, // 5 min
  });

  return { fileId, uploadUrl, expiresAt: new Date(Date.now() + 300_000) };
}
```

```typescript
// uploads.controller.ts
@Post(':fileId/confirm')
async confirm(@Param('fileId') fileId: string, @CurrentUser() user: AuthUser) {
  const file = await db.fileRecord.findFirstOrThrow({
    where: { id: fileId, organizationId: user.organizationId },
  });

  // Verify object exists in S3
  const head = await s3.headObject({ Bucket: env.S3_BUCKET, Key: file.key });
  if (head.ContentLength !== file.size) {
    throw new BadRequestException('Size mismatch');
  }

  await db.fileRecord.update({
    where: { id: fileId },
    data: { status: 'UPLOADED', confirmedAt: new Date() },
  });

  // Enqueue post-processing (virus scan, image variants, etc.)
  await queue.add('file.process', { fileId });

  return { fileId, url: getPublicUrl(file.key) };
}
```

---

## Frontend — Upload Component

```typescript
// components/FileUpload.tsx
export function FileUpload({ accept, maxSize, onUploaded }: Props) {
  const [files, setFiles] = useState<UploadingFile[]>([]);

  const { getRootProps, getInputProps, isDragActive } = useDropzone({
    accept, maxSize, onDrop: handleDrop,
  });

  async function handleDrop(accepted: File[]) {
    for (const file of accepted) {
      const id = nanoid();
      setFiles((f) => [...f, { id, file, progress: 0, status: 'uploading' }]);

      try {
        // 1. Get signed URL
        const { fileId, uploadUrl } = await uploadService.sign({
          filename: file.name,
          contentType: file.type,
          size: file.size,
        });

        // 2. Upload with progress
        await uploadToS3(uploadUrl, file, (progress) => {
          setFiles((f) => f.map((x) => x.id === id ? { ...x, progress } : x));
        });

        // 3. Confirm
        const result = await uploadService.confirm(fileId);

        setFiles((f) => f.map((x) => x.id === id ? { ...x, status: 'done', fileId } : x));
        onUploaded(result);
      } catch (e) {
        setFiles((f) => f.map((x) => x.id === id ? { ...x, status: 'error', error: humanizeError(e) } : x));
      }
    }
  }

  return (
    <div {...getRootProps()} className={isDragActive ? 'border-primary' : 'border-gray-300'}>
      <input {...getInputProps()} />
      <p>Drop files here, or click to select</p>
      <FileList files={files} onRetry={(id) => retry(id)} onRemove={(id) => remove(id)} />
    </div>
  );
}
```

```typescript
// services/uploadToS3.ts
export function uploadToS3(url: string, file: File, onProgress: (p: number) => void) {
  return new Promise<void>((resolve, reject) => {
    const xhr = new XMLHttpRequest();
    xhr.upload.onprogress = (e) => onProgress(e.lengthComputable ? (e.loaded / e.total) * 100 : 0);
    xhr.onload = () => xhr.status === 200 ? resolve() : reject(new Error(`Upload failed: ${xhr.status}`));
    xhr.onerror = () => reject(new Error('Network error'));
    xhr.open('PUT', url);
    xhr.setRequestHeader('Content-Type', file.type);
    xhr.send(file);
  });
}
```

(Fetch's `Request` doesn't expose upload progress; use XHR for now.)

---

## Validation Layers

| Layer | Validates | Why |
|---|---|---|
| Client (dropzone) | type, size, count | UX — reject before uploading |
| Sign endpoint | type, size, count | Security — client lies |
| S3 (via signed URL) | size limit (in URL), content-type | Defense in depth |
| Confirm endpoint | actual size matches, file exists | Final check |
| Post-process job | virus scan, content sniffing | Async safety |

---

## Image Processing

For avatars, thumbnails, etc., generate variants in a background job:

```typescript
// jobs/file.process.ts
async process(job: Job<{ fileId: string }>) {
  const file = await db.fileRecord.findUnique({ where: { id: job.data.fileId } });
  if (!file?.contentType.startsWith('image/')) return;

  const buffer = await s3.getObject({ Bucket: env.S3_BUCKET, Key: file.key });
  for (const variant of [{ name: 'sm', width: 200 }, { name: 'md', width: 600 }, { name: 'lg', width: 1200 }]) {
    const resized = await sharp(buffer).resize(variant.width).webp({ quality: 80 }).toBuffer();
    await s3.putObject({
      Bucket: env.S3_BUCKET,
      Key: `${file.key}.${variant.name}.webp`,
      Body: resized,
      ContentType: 'image/webp',
    });
  }
}
```

Alternative: use Cloudinary / imgix / Cloudflare Images for on-the-fly resizing.

---

## Virus Scanning

For user-uploaded files in any multi-tenant context:
- ClamAV (self-hosted)
- VirusTotal API (free tier)
- Cloud provider scanning (S3 + Lambda, GCS + Cloud Functions)

Mark file `INFECTED` if positive; delete from S3; alert.

---

## Access Control

Files belong to entities, scoped to organizations.

```typescript
// To serve a private file
@Get('files/:fileId')
async get(@Param('fileId') id: string, @CurrentUser() user: AuthUser) {
  const file = await db.fileRecord.findFirstOrThrow({
    where: { id, organizationId: user.organizationId },
  });

  // Either: stream through API (small files)
  // Or: redirect to signed GET URL (large files)
  const url = await s3.getSignedUrl('getObject', {
    Bucket: env.S3_BUCKET,
    Key: file.key,
    Expires: 60, // short-lived
  });
  return { url };
}
```

---

## Storage Lifecycle

- Pending uploads not confirmed within 1h → delete (clean up abandoned)
- Soft-deleted entity → keep files for restore window, then GC
- Large files (>50MB) cold-tier after 30 days

Cron job handles cleanup.

---

## Checklist

- [ ] Direct-to-S3 upload (not through API)
- [ ] Signed URL endpoint (short expiry, ≤10min)
- [ ] Confirm endpoint validates object exists
- [ ] FileRecord status: PENDING → UPLOADED → PROCESSED (or INFECTED, FAILED)
- [ ] Client-side validation (type, size) with friendly errors
- [ ] Server-side validation duplicates client checks (don't trust client)
- [ ] Per-file progress shown
- [ ] Multiple-file uploads supported
- [ ] Failed uploads can be retried
- [ ] Cancel button per upload
- [ ] Drag+drop AND click-to-select
- [ ] Background job for post-processing (variants, virus scan)
- [ ] Access control on file fetches (tenant scoped)
- [ ] Signed GET URLs for private files (short expiry)
- [ ] Cleanup job for abandoned uploads
- [ ] Reasonable max size enforced

---

## Pitfalls

- **Files through API server** → maxes out request size limits, RAM, bandwidth. Direct S3 upload.
- **No size validation server-side** → client says "1MB", uploads 10GB. Validate both sides.
- **Public bucket** → all files publicly accessible by URL. Default to private + signed URLs.
- **Long-lived signed URLs** → leak = forever access. Short expiry (5min upload, 60s read).
- **No virus scan in multi-tenant** → user uploads malware, downloads to other users.
- **Sync image resize during upload** → blocks API thread. Background job.
- **Pending uploads accumulating** → leak storage budget. Cleanup cron.
- **No retry on transient S3 failures** → user has to re-upload entirely.

---

## Last Updated

YYYY-MM-DD — by `<project>`
