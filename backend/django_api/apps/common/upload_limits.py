from django.core.files.uploadhandler import FileUploadHandler, StopUpload

MAX_REQUEST_BYTES = 26 * 1024 * 1024


class SizeLimitUploadHandler(FileUploadHandler):

    def __init__(self, *args, **kwargs) -> None:
        super().__init__(*args, **kwargs)
        self._received = 0

    def receive_data_chunk(self, raw_data: bytes, start: int) -> bytes:
        self._received += len(raw_data)
        if self._received > MAX_REQUEST_BYTES:
            raise StopUpload(connection_reset=True)
        return raw_data

    def file_complete(self, file_size: int):
        return None
