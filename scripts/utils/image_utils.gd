extends Node
class_name ImageUtils

## BLOB转Texture
static func blob_to_texture(blob:PackedByteArray) -> Texture2D:
	if blob == null or blob.size() == 0:
		return null

	var image:Image = Image.new()
	var err = image.load_png_from_buffer(blob)

	if err != OK:
		print("ImageUtils: 图片解码失败")
		return null

	return ImageTexture.create_from_image(image)
