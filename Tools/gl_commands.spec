# api	optional	field	return	parameters (C)	library: 1 for a command opengl32.dll exports (OpenGL 1.1), asked of the library first. The source of the generated tables: python Tools/gen_gl.py
gl	0	getString	const GLchar *	GLenum name	1
gl	0	getStringi	const GLchar *	GLenum name, GLuint index	0
gl	0	getError	GLenum	void	1
gl	0	getIntegerv	void	GLenum pname, GLint *data	1
gl	0	getIntegeri_v	void	GLenum target, GLuint index, GLint *data	0
gl	0	getFloatv	void	GLenum pname, GLfloat *data	1
gl	0	getBooleanv	void	GLenum pname, GLboolean *data	1
gl	0	viewport	void	GLint x, GLint y, GLsizei width, GLsizei height	1
gl	0	scissor	void	GLint x, GLint y, GLsizei width, GLsizei height	1
gl	0	enable	void	GLenum capability	1
gl	0	disable	void	GLenum capability	1
gl	0	enablei	void	GLenum capability, GLuint index	0
gl	0	disablei	void	GLenum capability, GLuint index	0
gl	0	isEnabled	GLboolean	GLenum capability	1
gl	0	hint	void	GLenum target, GLenum mode	1
gl	0	pixelStorei	void	GLenum pname, GLint param	1
gl	0	clear	void	GLbitfield mask	1
gl	0	clearColor	void	GLfloat red, GLfloat green, GLfloat blue, GLfloat alpha	1
gl	0	clearDepth	void	GLdouble depth	1
gl	0	clearStencil	void	GLint s	1
gl	0	clearBufferfv	void	GLenum buffer, GLint draw_buffer, const GLfloat *value	0
gl	0	clearBufferiv	void	GLenum buffer, GLint draw_buffer, const GLint *value	0
gl	0	clearBufferuiv	void	GLenum buffer, GLint draw_buffer, const GLuint *value	0
gl	0	clearBufferfi	void	GLenum buffer, GLint draw_buffer, GLfloat depth, GLint stencil	0
gl	0	colorMask	void	GLboolean red, GLboolean green, GLboolean blue, GLboolean alpha	1
gl	0	depthMask	void	GLboolean flag	1
gl	0	depthFunc	void	GLenum func	1
gl	0	depthRange	void	GLdouble near, GLdouble far	1
gl	0	stencilMask	void	GLuint mask	1
gl	0	stencilMaskSeparate	void	GLenum face, GLuint mask	0
gl	0	stencilFunc	void	GLenum func, GLint ref, GLuint mask	1
gl	0	stencilFuncSeparate	void	GLenum face, GLenum func, GLint ref, GLuint mask	0
gl	0	stencilOp	void	GLenum sfail, GLenum dpfail, GLenum dppass	1
gl	0	stencilOpSeparate	void	GLenum face, GLenum sfail, GLenum dpfail, GLenum dppass	0
gl	0	blendFunc	void	GLenum src, GLenum dst	1
gl	0	blendFuncSeparate	void	GLenum src_rgb, GLenum dst_rgb, GLenum src_alpha, GLenum dst_alpha	0
gl	0	blendEquation	void	GLenum mode	0
gl	0	blendEquationSeparate	void	GLenum mode_rgb, GLenum mode_alpha	0
gl	0	blendColor	void	GLfloat red, GLfloat green, GLfloat blue, GLfloat alpha	0
gl	0	cullFace	void	GLenum mode	1
gl	0	frontFace	void	GLenum mode	1
gl	0	polygonMode	void	GLenum face, GLenum mode	1
gl	0	polygonOffset	void	GLfloat factor, GLfloat units	1
gl	0	lineWidth	void	GLfloat width	1
gl	0	pointSize	void	GLfloat size	1
gl	0	sampleCoverage	void	GLfloat value, GLboolean invert	0
gl	0	finish	void	void	1
gl	0	flush	void	void	1
gl	0	genBuffers	void	GLsizei n, GLuint *buffers	0
gl	0	deleteBuffers	void	GLsizei n, const GLuint *buffers	0
gl	0	isBuffer	GLboolean	GLuint buffer	0
gl	0	bindBuffer	void	GLenum target, GLuint buffer	0
gl	0	bindBufferBase	void	GLenum target, GLuint index, GLuint buffer	0
gl	0	bindBufferRange	void	GLenum target, GLuint index, GLuint buffer, GLintptr offset, GLsizeiptr size	0
gl	0	bufferData	void	GLenum target, GLsizeiptr size, const void *data, GLenum usage	0
gl	0	bufferSubData	void	GLenum target, GLintptr offset, GLsizeiptr size, const void *data	0
gl	0	getBufferSubData	void	GLenum target, GLintptr offset, GLsizeiptr size, void *data	0
gl	0	getBufferParameteriv	void	GLenum target, GLenum pname, GLint *params	0
gl	0	copyBufferSubData	void	GLenum read_target, GLenum write_target, GLintptr read_offset, GLintptr write_offset, GLsizeiptr size	0
gl	0	mapBuffer	void *	GLenum target, GLenum access	0
gl	0	mapBufferRange	void *	GLenum target, GLintptr offset, GLsizeiptr length, GLbitfield access	0
gl	0	flushMappedBufferRange	void	GLenum target, GLintptr offset, GLsizeiptr length	0
gl	0	unmapBuffer	GLboolean	GLenum target	0
gl	0	genVertexArrays	void	GLsizei n, GLuint *arrays	0
gl	0	deleteVertexArrays	void	GLsizei n, const GLuint *arrays	0
gl	0	isVertexArray	GLboolean	GLuint array	0
gl	0	bindVertexArray	void	GLuint array	0
gl	0	enableVertexAttribArray	void	GLuint index	0
gl	0	disableVertexAttribArray	void	GLuint index	0
gl	0	vertexAttribPointer	void	GLuint index, GLint size, GLenum kind, GLboolean normalized, GLsizei stride, const void *pointer	0
gl	0	vertexAttribIPointer	void	GLuint index, GLint size, GLenum kind, GLsizei stride, const void *pointer	0
gl	0	vertexAttribDivisor	void	GLuint index, GLuint divisor	0
gl	0	getVertexAttribiv	void	GLuint index, GLenum pname, GLint *params	0
gl	0	getVertexAttribfv	void	GLuint index, GLenum pname, GLfloat *params	0
gl	0	vertexAttrib1f	void	GLuint index, GLfloat v0	0
gl	0	vertexAttrib2f	void	GLuint index, GLfloat v0, GLfloat v1	0
gl	0	vertexAttrib3f	void	GLuint index, GLfloat v0, GLfloat v1, GLfloat v2	0
gl	0	vertexAttrib4f	void	GLuint index, GLfloat v0, GLfloat v1, GLfloat v2, GLfloat v3	0
gl	0	vertexAttrib4fv	void	GLuint index, const GLfloat *v	0
gl	0	drawArrays	void	GLenum mode, GLint first, GLsizei count	1
gl	0	drawArraysInstanced	void	GLenum mode, GLint first, GLsizei count, GLsizei instances	0
gl	0	drawElements	void	GLenum mode, GLsizei count, GLenum kind, const void *indices	1
gl	0	drawElementsInstanced	void	GLenum mode, GLsizei count, GLenum kind, const void *indices, GLsizei instances	0
gl	0	drawRangeElements	void	GLenum mode, GLuint start, GLuint end, GLsizei count, GLenum kind, const void *indices	0
gl	0	drawElementsBaseVertex	void	GLenum mode, GLsizei count, GLenum kind, const void *indices, GLint base_vertex	0
gl	0	multiDrawArrays	void	GLenum mode, const GLint *first, const GLsizei *count, GLsizei draw_count	0
gl	0	primitiveRestartIndex	void	GLuint index	0
gl	0	createShader	GLuint	GLenum kind	0
gl	0	deleteShader	void	GLuint shader	0
gl	0	isShader	GLboolean	GLuint shader	0
gl	0	shaderSource	void	GLuint shader, GLsizei count, const GLchar *const *strings, const GLint *lengths	0
gl	0	compileShader	void	GLuint shader	0
gl	0	getShaderiv	void	GLuint shader, GLenum pname, GLint *params	0
gl	0	getShaderInfoLog	void	GLuint shader, GLsizei buf_size, GLsizei *length, GLchar *info_log	0
gl	0	getShaderSource	void	GLuint shader, GLsizei buf_size, GLsizei *length, GLchar *source	0
gl	0	createProgram	GLuint	void	0
gl	0	deleteProgram	void	GLuint program	0
gl	0	isProgram	GLboolean	GLuint program	0
gl	0	attachShader	void	GLuint program, GLuint shader	0
gl	0	detachShader	void	GLuint program, GLuint shader	0
gl	0	linkProgram	void	GLuint program	0
gl	0	useProgram	void	GLuint program	0
gl	0	validateProgram	void	GLuint program	0
gl	0	getProgramiv	void	GLuint program, GLenum pname, GLint *params	0
gl	0	getProgramInfoLog	void	GLuint program, GLsizei buf_size, GLsizei *length, GLchar *info_log	0
gl	0	getAttribLocation	GLint	GLuint program, const GLchar *name	0
gl	0	bindAttribLocation	void	GLuint program, GLuint index, const GLchar *name	0
gl	0	getActiveAttrib	void	GLuint program, GLuint index, GLsizei buf_size, GLsizei *length, GLint *size, GLenum *kind, GLchar *name	0
gl	0	getUniformLocation	GLint	GLuint program, const GLchar *name	0
gl	0	getActiveUniform	void	GLuint program, GLuint index, GLsizei buf_size, GLsizei *length, GLint *size, GLenum *kind, GLchar *name	0
gl	0	getUniformBlockIndex	GLuint	GLuint program, const GLchar *name	0
gl	0	uniformBlockBinding	void	GLuint program, GLuint block, GLuint binding	0
gl	0	bindFragDataLocation	void	GLuint program, GLuint color, const GLchar *name	0
gl	0	getFragDataLocation	GLint	GLuint program, const GLchar *name	0
gl	0	uniform1f	void	GLint location, GLfloat v0	0
gl	0	uniform2f	void	GLint location, GLfloat v0, GLfloat v1	0
gl	0	uniform3f	void	GLint location, GLfloat v0, GLfloat v1, GLfloat v2	0
gl	0	uniform4f	void	GLint location, GLfloat v0, GLfloat v1, GLfloat v2, GLfloat v3	0
gl	0	uniform1i	void	GLint location, GLint v0	0
gl	0	uniform2i	void	GLint location, GLint v0, GLint v1	0
gl	0	uniform3i	void	GLint location, GLint v0, GLint v1, GLint v2	0
gl	0	uniform4i	void	GLint location, GLint v0, GLint v1, GLint v2, GLint v3	0
gl	0	uniform1ui	void	GLint location, GLuint v0	0
gl	0	uniform1fv	void	GLint location, GLsizei count, const GLfloat *value	0
gl	0	uniform2fv	void	GLint location, GLsizei count, const GLfloat *value	0
gl	0	uniform3fv	void	GLint location, GLsizei count, const GLfloat *value	0
gl	0	uniform4fv	void	GLint location, GLsizei count, const GLfloat *value	0
gl	0	uniform1iv	void	GLint location, GLsizei count, const GLint *value	0
gl	0	uniform2iv	void	GLint location, GLsizei count, const GLint *value	0
gl	0	uniform3iv	void	GLint location, GLsizei count, const GLint *value	0
gl	0	uniform4iv	void	GLint location, GLsizei count, const GLint *value	0
gl	0	uniformMatrix2fv	void	GLint location, GLsizei count, GLboolean transpose, const GLfloat *value	0
gl	0	uniformMatrix3fv	void	GLint location, GLsizei count, GLboolean transpose, const GLfloat *value	0
gl	0	uniformMatrix4fv	void	GLint location, GLsizei count, GLboolean transpose, const GLfloat *value	0
gl	0	genTextures	void	GLsizei n, GLuint *textures	1
gl	0	deleteTextures	void	GLsizei n, const GLuint *textures	1
gl	0	isTexture	GLboolean	GLuint texture	1
gl	0	bindTexture	void	GLenum target, GLuint texture	1
gl	0	activeTexture	void	GLenum texture	0
gl	0	generateMipmap	void	GLenum target	0
gl	0	texImage2D	void	GLenum target, GLint level, GLint internal_format, GLsizei width, GLsizei height, GLint border, GLenum format, GLenum kind, const void *pixels	1
gl	0	texImage3D	void	GLenum target, GLint level, GLint internal_format, GLsizei width, GLsizei height, GLsizei depth, GLint border, GLenum format, GLenum kind, const void *pixels	0
gl	0	texSubImage2D	void	GLenum target, GLint level, GLint xoffset, GLint yoffset, GLsizei width, GLsizei height, GLenum format, GLenum kind, const void *pixels	1
gl	0	texSubImage3D	void	GLenum target, GLint level, GLint xoffset, GLint yoffset, GLint zoffset, GLsizei width, GLsizei height, GLsizei depth, GLenum format, GLenum kind, const void *pixels	0
gl	0	copyTexImage2D	void	GLenum target, GLint level, GLenum internal_format, GLint x, GLint y, GLsizei width, GLsizei height, GLint border	1
gl	0	copyTexSubImage2D	void	GLenum target, GLint level, GLint xoffset, GLint yoffset, GLint x, GLint y, GLsizei width, GLsizei height	1
gl	0	compressedTexImage2D	void	GLenum target, GLint level, GLenum internal_format, GLsizei width, GLsizei height, GLint border, GLsizei image_size, const void *data	0
gl	0	compressedTexSubImage2D	void	GLenum target, GLint level, GLint xoffset, GLint yoffset, GLsizei width, GLsizei height, GLenum format, GLsizei image_size, const void *data	0
gl	0	getTexImage	void	GLenum target, GLint level, GLenum format, GLenum kind, void *pixels	1
gl	0	texParameteri	void	GLenum target, GLenum pname, GLint param	1
gl	0	texParameterf	void	GLenum target, GLenum pname, GLfloat param	1
gl	0	texParameteriv	void	GLenum target, GLenum pname, const GLint *params	1
gl	0	texParameterfv	void	GLenum target, GLenum pname, const GLfloat *params	1
gl	0	getTexParameteriv	void	GLenum target, GLenum pname, GLint *params	1
gl	0	getTexParameterfv	void	GLenum target, GLenum pname, GLfloat *params	1
gl	0	texBuffer	void	GLenum target, GLenum internal_format, GLuint buffer	0
gl	0	genSamplers	void	GLsizei n, GLuint *samplers	0
gl	0	deleteSamplers	void	GLsizei n, const GLuint *samplers	0
gl	0	bindSampler	void	GLuint unit, GLuint sampler	0
gl	0	samplerParameteri	void	GLuint sampler, GLenum pname, GLint param	0
gl	0	samplerParameterf	void	GLuint sampler, GLenum pname, GLfloat param	0
gl	0	genFramebuffers	void	GLsizei n, GLuint *framebuffers	0
gl	0	deleteFramebuffers	void	GLsizei n, const GLuint *framebuffers	0
gl	0	isFramebuffer	GLboolean	GLuint framebuffer	0
gl	0	bindFramebuffer	void	GLenum target, GLuint framebuffer	0
gl	0	checkFramebufferStatus	GLenum	GLenum target	0
gl	0	framebufferTexture2D	void	GLenum target, GLenum attachment, GLenum tex_target, GLuint texture, GLint level	0
gl	0	framebufferTextureLayer	void	GLenum target, GLenum attachment, GLuint texture, GLint level, GLint layer	0
gl	0	framebufferRenderbuffer	void	GLenum target, GLenum attachment, GLenum renderbuffer_target, GLuint renderbuffer	0
gl	0	getFramebufferAttachmentParameteriv	void	GLenum target, GLenum attachment, GLenum pname, GLint *params	0
gl	0	blitFramebuffer	void	GLint src_x0, GLint src_y0, GLint src_x1, GLint src_y1, GLint dst_x0, GLint dst_y0, GLint dst_x1, GLint dst_y1, GLbitfield mask, GLenum filter	0
gl	0	drawBuffer	void	GLenum buf	1
gl	0	drawBuffers	void	GLsizei n, const GLenum *bufs	0
gl	0	readBuffer	void	GLenum src	1
gl	0	readPixels	void	GLint x, GLint y, GLsizei width, GLsizei height, GLenum format, GLenum kind, void *pixels	1
gl	0	genRenderbuffers	void	GLsizei n, GLuint *renderbuffers	0
gl	0	deleteRenderbuffers	void	GLsizei n, const GLuint *renderbuffers	0
gl	0	isRenderbuffer	GLboolean	GLuint renderbuffer	0
gl	0	bindRenderbuffer	void	GLenum target, GLuint renderbuffer	0
gl	0	renderbufferStorage	void	GLenum target, GLenum internal_format, GLsizei width, GLsizei height	0
gl	0	renderbufferStorageMultisample	void	GLenum target, GLsizei samples, GLenum internal_format, GLsizei width, GLsizei height	0
gl	0	getRenderbufferParameteriv	void	GLenum target, GLenum pname, GLint *params	0
gl	0	genQueries	void	GLsizei n, GLuint *ids	0
gl	0	deleteQueries	void	GLsizei n, const GLuint *ids	0
gl	0	beginQuery	void	GLenum target, GLuint id	0
gl	0	endQuery	void	GLenum target	0
gl	0	getQueryObjectiv	void	GLuint id, GLenum pname, GLint *params	0
gl	0	getQueryObjectuiv	void	GLuint id, GLenum pname, GLuint *params	0
gl	0	fenceSync	GLsync	GLenum condition, GLbitfield flags	0
gl	0	clientWaitSync	GLenum	GLsync sync, GLbitfield flags, GLuint64 timeout	0
gl	0	waitSync	void	GLsync sync, GLbitfield flags, GLuint64 timeout	0
gl	0	deleteSync	void	GLsync sync	0
gl	0	isSync	GLboolean	GLsync sync	0
gl	0	beginTransformFeedback	void	GLenum primitive_mode	0
gl	0	endTransformFeedback	void	void	0
gl	0	transformFeedbackVaryings	void	GLuint program, GLsizei count, const GLchar *const *varyings, GLenum buffer_mode	0
gl	1	texStorage2D	void	GLenum target, GLsizei levels, GLenum internal_format, GLsizei width, GLsizei height	0
gl	1	texStorage3D	void	GLenum target, GLsizei levels, GLenum internal_format, GLsizei width, GLsizei height, GLsizei depth	0
gl	1	bindVertexBuffer	void	GLuint binding_index, GLuint buffer, GLintptr offset, GLsizei stride	0
gl	1	vertexAttribFormat	void	GLuint attrib_index, GLint size, GLenum kind, GLboolean normalized, GLuint relative_offset	0
gl	1	vertexAttribIFormat	void	GLuint attrib_index, GLint size, GLenum kind, GLuint relative_offset	0
gl	1	vertexAttribBinding	void	GLuint attrib_index, GLuint binding_index	0
gl	1	vertexBindingDivisor	void	GLuint binding_index, GLuint divisor	0
gl	1	bufferStorage	void	GLenum target, GLsizeiptr size, const void *data, GLbitfield flags	0
gl	1	debugMessageCallback	void	GLDEBUGPROC callback, const void *user_param	0
gl	1	debugMessageControl	void	GLenum source, GLenum kind, GLenum severity, GLsizei count, const GLuint *ids, GLboolean enabled	0
gl	1	debugMessageInsert	void	GLenum source, GLenum kind, GLuint id, GLenum severity, GLsizei length, const GLchar *buf	0
gl	1	objectLabel	void	GLenum identifier, GLuint name, GLsizei length, const GLchar *label	0
gl	1	pushDebugGroup	void	GLenum source, GLuint id, GLsizei length, const GLchar *message	0
gl	1	popDebugGroup	void	void	0
gl	1	dispatchCompute	void	GLuint groups_x, GLuint groups_y, GLuint groups_z	0
gl	1	memoryBarrier	void	GLbitfield barriers	0
gl	1	bindImageTexture	void	GLuint unit, GLuint texture, GLint level, GLboolean layered, GLint layer, GLenum access, GLenum format	0
gl	1	invalidateFramebuffer	void	GLenum target, GLsizei count, const GLenum *attachments	0
gl	1	getProgramBinary	void	GLuint program, GLsizei buf_size, GLsizei *length, GLenum *binary_format, void *binary	0
gl	1	programBinary	void	GLuint program, GLenum binary_format, const void *binary, GLsizei length	0
gles	0	getString	const GLchar *	GLenum name	0
gles	0	getError	GLenum	void	0
gles	0	getIntegerv	void	GLenum pname, GLint *data	0
gles	0	getFloatv	void	GLenum pname, GLfloat *data	0
gles	0	getBooleanv	void	GLenum pname, GLboolean *data	0
gles	0	getShaderPrecisionFormat	void	GLenum shader_type, GLenum precision_type, GLint *range, GLint *precision	0
gles	0	viewport	void	GLint x, GLint y, GLsizei width, GLsizei height	0
gles	0	scissor	void	GLint x, GLint y, GLsizei width, GLsizei height	0
gles	0	enable	void	GLenum capability	0
gles	0	disable	void	GLenum capability	0
gles	0	isEnabled	GLboolean	GLenum capability	0
gles	0	hint	void	GLenum target, GLenum mode	0
gles	0	pixelStorei	void	GLenum pname, GLint param	0
gles	0	clear	void	GLbitfield mask	0
gles	0	clearColor	void	GLfloat red, GLfloat green, GLfloat blue, GLfloat alpha	0
gles	0	clearDepthf	void	GLfloat depth	0
gles	0	clearStencil	void	GLint s	0
gles	0	colorMask	void	GLboolean red, GLboolean green, GLboolean blue, GLboolean alpha	0
gles	0	depthMask	void	GLboolean flag	0
gles	0	depthFunc	void	GLenum func	0
gles	0	depthRangef	void	GLfloat near, GLfloat far	0
gles	0	stencilMask	void	GLuint mask	0
gles	0	stencilMaskSeparate	void	GLenum face, GLuint mask	0
gles	0	stencilFunc	void	GLenum func, GLint ref, GLuint mask	0
gles	0	stencilFuncSeparate	void	GLenum face, GLenum func, GLint ref, GLuint mask	0
gles	0	stencilOp	void	GLenum sfail, GLenum dpfail, GLenum dppass	0
gles	0	stencilOpSeparate	void	GLenum face, GLenum sfail, GLenum dpfail, GLenum dppass	0
gles	0	blendFunc	void	GLenum src, GLenum dst	0
gles	0	blendFuncSeparate	void	GLenum src_rgb, GLenum dst_rgb, GLenum src_alpha, GLenum dst_alpha	0
gles	0	blendEquation	void	GLenum mode	0
gles	0	blendEquationSeparate	void	GLenum mode_rgb, GLenum mode_alpha	0
gles	0	blendColor	void	GLfloat red, GLfloat green, GLfloat blue, GLfloat alpha	0
gles	0	cullFace	void	GLenum mode	0
gles	0	frontFace	void	GLenum mode	0
gles	0	polygonOffset	void	GLfloat factor, GLfloat units	0
gles	0	lineWidth	void	GLfloat width	0
gles	0	sampleCoverage	void	GLfloat value, GLboolean invert	0
gles	0	finish	void	void	0
gles	0	flush	void	void	0
gles	0	genBuffers	void	GLsizei n, GLuint *buffers	0
gles	0	deleteBuffers	void	GLsizei n, const GLuint *buffers	0
gles	0	isBuffer	GLboolean	GLuint buffer	0
gles	0	bindBuffer	void	GLenum target, GLuint buffer	0
gles	0	bufferData	void	GLenum target, GLsizeiptr size, const void *data, GLenum usage	0
gles	0	bufferSubData	void	GLenum target, GLintptr offset, GLsizeiptr size, const void *data	0
gles	0	getBufferParameteriv	void	GLenum target, GLenum pname, GLint *params	0
gles	0	enableVertexAttribArray	void	GLuint index	0
gles	0	disableVertexAttribArray	void	GLuint index	0
gles	0	vertexAttribPointer	void	GLuint index, GLint size, GLenum kind, GLboolean normalized, GLsizei stride, const void *pointer	0
gles	0	getVertexAttribiv	void	GLuint index, GLenum pname, GLint *params	0
gles	0	getVertexAttribfv	void	GLuint index, GLenum pname, GLfloat *params	0
gles	0	vertexAttrib1f	void	GLuint index, GLfloat v0	0
gles	0	vertexAttrib2f	void	GLuint index, GLfloat v0, GLfloat v1	0
gles	0	vertexAttrib3f	void	GLuint index, GLfloat v0, GLfloat v1, GLfloat v2	0
gles	0	vertexAttrib4f	void	GLuint index, GLfloat v0, GLfloat v1, GLfloat v2, GLfloat v3	0
gles	0	vertexAttrib4fv	void	GLuint index, const GLfloat *v	0
gles	0	drawArrays	void	GLenum mode, GLint first, GLsizei count	0
gles	0	drawElements	void	GLenum mode, GLsizei count, GLenum kind, const void *indices	0
gles	0	createShader	GLuint	GLenum kind	0
gles	0	deleteShader	void	GLuint shader	0
gles	0	isShader	GLboolean	GLuint shader	0
gles	0	shaderSource	void	GLuint shader, GLsizei count, const GLchar *const *strings, const GLint *lengths	0
gles	0	compileShader	void	GLuint shader	0
gles	0	getShaderiv	void	GLuint shader, GLenum pname, GLint *params	0
gles	0	getShaderInfoLog	void	GLuint shader, GLsizei buf_size, GLsizei *length, GLchar *info_log	0
gles	0	getShaderSource	void	GLuint shader, GLsizei buf_size, GLsizei *length, GLchar *source	0
gles	0	shaderBinary	void	GLsizei count, const GLuint *shaders, GLenum binary_format, const void *binary, GLsizei length	0
gles	0	releaseShaderCompiler	void	void	0
gles	0	createProgram	GLuint	void	0
gles	0	deleteProgram	void	GLuint program	0
gles	0	isProgram	GLboolean	GLuint program	0
gles	0	attachShader	void	GLuint program, GLuint shader	0
gles	0	detachShader	void	GLuint program, GLuint shader	0
gles	0	linkProgram	void	GLuint program	0
gles	0	useProgram	void	GLuint program	0
gles	0	validateProgram	void	GLuint program	0
gles	0	getProgramiv	void	GLuint program, GLenum pname, GLint *params	0
gles	0	getProgramInfoLog	void	GLuint program, GLsizei buf_size, GLsizei *length, GLchar *info_log	0
gles	0	getAttribLocation	GLint	GLuint program, const GLchar *name	0
gles	0	bindAttribLocation	void	GLuint program, GLuint index, const GLchar *name	0
gles	0	getActiveAttrib	void	GLuint program, GLuint index, GLsizei buf_size, GLsizei *length, GLint *size, GLenum *kind, GLchar *name	0
gles	0	getUniformLocation	GLint	GLuint program, const GLchar *name	0
gles	0	getActiveUniform	void	GLuint program, GLuint index, GLsizei buf_size, GLsizei *length, GLint *size, GLenum *kind, GLchar *name	0
gles	0	uniform1f	void	GLint location, GLfloat v0	0
gles	0	uniform2f	void	GLint location, GLfloat v0, GLfloat v1	0
gles	0	uniform3f	void	GLint location, GLfloat v0, GLfloat v1, GLfloat v2	0
gles	0	uniform4f	void	GLint location, GLfloat v0, GLfloat v1, GLfloat v2, GLfloat v3	0
gles	0	uniform1i	void	GLint location, GLint v0	0
gles	0	uniform2i	void	GLint location, GLint v0, GLint v1	0
gles	0	uniform3i	void	GLint location, GLint v0, GLint v1, GLint v2	0
gles	0	uniform4i	void	GLint location, GLint v0, GLint v1, GLint v2, GLint v3	0
gles	0	uniform1fv	void	GLint location, GLsizei count, const GLfloat *value	0
gles	0	uniform2fv	void	GLint location, GLsizei count, const GLfloat *value	0
gles	0	uniform3fv	void	GLint location, GLsizei count, const GLfloat *value	0
gles	0	uniform4fv	void	GLint location, GLsizei count, const GLfloat *value	0
gles	0	uniform1iv	void	GLint location, GLsizei count, const GLint *value	0
gles	0	uniform2iv	void	GLint location, GLsizei count, const GLint *value	0
gles	0	uniform3iv	void	GLint location, GLsizei count, const GLint *value	0
gles	0	uniform4iv	void	GLint location, GLsizei count, const GLint *value	0
gles	0	uniformMatrix2fv	void	GLint location, GLsizei count, GLboolean transpose, const GLfloat *value	0
gles	0	uniformMatrix3fv	void	GLint location, GLsizei count, GLboolean transpose, const GLfloat *value	0
gles	0	uniformMatrix4fv	void	GLint location, GLsizei count, GLboolean transpose, const GLfloat *value	0
gles	0	genTextures	void	GLsizei n, GLuint *textures	0
gles	0	deleteTextures	void	GLsizei n, const GLuint *textures	0
gles	0	isTexture	GLboolean	GLuint texture	0
gles	0	bindTexture	void	GLenum target, GLuint texture	0
gles	0	activeTexture	void	GLenum texture	0
gles	0	generateMipmap	void	GLenum target	0
gles	0	texImage2D	void	GLenum target, GLint level, GLint internal_format, GLsizei width, GLsizei height, GLint border, GLenum format, GLenum kind, const void *pixels	0
gles	0	texSubImage2D	void	GLenum target, GLint level, GLint xoffset, GLint yoffset, GLsizei width, GLsizei height, GLenum format, GLenum kind, const void *pixels	0
gles	0	copyTexImage2D	void	GLenum target, GLint level, GLenum internal_format, GLint x, GLint y, GLsizei width, GLsizei height, GLint border	0
gles	0	copyTexSubImage2D	void	GLenum target, GLint level, GLint xoffset, GLint yoffset, GLint x, GLint y, GLsizei width, GLsizei height	0
gles	0	compressedTexImage2D	void	GLenum target, GLint level, GLenum internal_format, GLsizei width, GLsizei height, GLint border, GLsizei image_size, const void *data	0
gles	0	compressedTexSubImage2D	void	GLenum target, GLint level, GLint xoffset, GLint yoffset, GLsizei width, GLsizei height, GLenum format, GLsizei image_size, const void *data	0
gles	0	texParameteri	void	GLenum target, GLenum pname, GLint param	0
gles	0	texParameterf	void	GLenum target, GLenum pname, GLfloat param	0
gles	0	texParameteriv	void	GLenum target, GLenum pname, const GLint *params	0
gles	0	texParameterfv	void	GLenum target, GLenum pname, const GLfloat *params	0
gles	0	getTexParameteriv	void	GLenum target, GLenum pname, GLint *params	0
gles	0	getTexParameterfv	void	GLenum target, GLenum pname, GLfloat *params	0
gles	0	genFramebuffers	void	GLsizei n, GLuint *framebuffers	0
gles	0	deleteFramebuffers	void	GLsizei n, const GLuint *framebuffers	0
gles	0	isFramebuffer	GLboolean	GLuint framebuffer	0
gles	0	bindFramebuffer	void	GLenum target, GLuint framebuffer	0
gles	0	checkFramebufferStatus	GLenum	GLenum target	0
gles	0	framebufferTexture2D	void	GLenum target, GLenum attachment, GLenum tex_target, GLuint texture, GLint level	0
gles	0	framebufferRenderbuffer	void	GLenum target, GLenum attachment, GLenum renderbuffer_target, GLuint renderbuffer	0
gles	0	getFramebufferAttachmentParameteriv	void	GLenum target, GLenum attachment, GLenum pname, GLint *params	0
gles	0	readPixels	void	GLint x, GLint y, GLsizei width, GLsizei height, GLenum format, GLenum kind, void *pixels	0
gles	0	genRenderbuffers	void	GLsizei n, GLuint *renderbuffers	0
gles	0	deleteRenderbuffers	void	GLsizei n, const GLuint *renderbuffers	0
gles	0	isRenderbuffer	GLboolean	GLuint renderbuffer	0
gles	0	bindRenderbuffer	void	GLenum target, GLuint renderbuffer	0
gles	0	renderbufferStorage	void	GLenum target, GLenum internal_format, GLsizei width, GLsizei height	0
gles	0	getRenderbufferParameteriv	void	GLenum target, GLenum pname, GLint *params	0
gles	1	getStringi	const GLchar *	GLenum name, GLuint index	0
gles	1	getIntegeri_v	void	GLenum target, GLuint index, GLint *data	0
gles	1	genVertexArrays	void	GLsizei n, GLuint *arrays	0
gles	1	deleteVertexArrays	void	GLsizei n, const GLuint *arrays	0
gles	1	isVertexArray	GLboolean	GLuint array	0
gles	1	bindVertexArray	void	GLuint array	0
gles	1	drawArraysInstanced	void	GLenum mode, GLint first, GLsizei count, GLsizei instances	0
gles	1	drawElementsInstanced	void	GLenum mode, GLsizei count, GLenum kind, const void *indices, GLsizei instances	0
gles	1	drawRangeElements	void	GLenum mode, GLuint start, GLuint end, GLsizei count, GLenum kind, const void *indices	0
gles	1	vertexAttribDivisor	void	GLuint index, GLuint divisor	0
gles	1	vertexAttribIPointer	void	GLuint index, GLint size, GLenum kind, GLsizei stride, const void *pointer	0
gles	1	mapBufferRange	void *	GLenum target, GLintptr offset, GLsizeiptr length, GLbitfield access	0
gles	1	unmapBuffer	GLboolean	GLenum target	0
gles	1	flushMappedBufferRange	void	GLenum target, GLintptr offset, GLsizeiptr length	0
gles	1	copyBufferSubData	void	GLenum read_target, GLenum write_target, GLintptr read_offset, GLintptr write_offset, GLsizeiptr size	0
gles	1	bindBufferBase	void	GLenum target, GLuint index, GLuint buffer	0
gles	1	bindBufferRange	void	GLenum target, GLuint index, GLuint buffer, GLintptr offset, GLsizeiptr size	0
gles	1	getUniformBlockIndex	GLuint	GLuint program, const GLchar *name	0
gles	1	uniformBlockBinding	void	GLuint program, GLuint block, GLuint binding	0
gles	1	getFragDataLocation	GLint	GLuint program, const GLchar *name	0
gles	1	uniform1ui	void	GLint location, GLuint v0	0
gles	1	uniform2ui	void	GLint location, GLuint v0, GLuint v1	0
gles	1	uniform3ui	void	GLint location, GLuint v0, GLuint v1, GLuint v2	0
gles	1	uniform4ui	void	GLint location, GLuint v0, GLuint v1, GLuint v2, GLuint v3	0
gles	1	uniform1uiv	void	GLint location, GLsizei count, const GLuint *value	0
gles	1	texImage3D	void	GLenum target, GLint level, GLint internal_format, GLsizei width, GLsizei height, GLsizei depth, GLint border, GLenum format, GLenum kind, const void *pixels	0
gles	1	texSubImage3D	void	GLenum target, GLint level, GLint xoffset, GLint yoffset, GLint zoffset, GLsizei width, GLsizei height, GLsizei depth, GLenum format, GLenum kind, const void *pixels	0
gles	1	copyTexSubImage3D	void	GLenum target, GLint level, GLint xoffset, GLint yoffset, GLint zoffset, GLint x, GLint y, GLsizei width, GLsizei height	0
gles	1	compressedTexImage3D	void	GLenum target, GLint level, GLenum internal_format, GLsizei width, GLsizei height, GLsizei depth, GLint border, GLsizei image_size, const void *data	0
gles	1	texStorage2D	void	GLenum target, GLsizei levels, GLenum internal_format, GLsizei width, GLsizei height	0
gles	1	texStorage3D	void	GLenum target, GLsizei levels, GLenum internal_format, GLsizei width, GLsizei height, GLsizei depth	0
gles	1	genSamplers	void	GLsizei n, GLuint *samplers	0
gles	1	deleteSamplers	void	GLsizei n, const GLuint *samplers	0
gles	1	bindSampler	void	GLuint unit, GLuint sampler	0
gles	1	samplerParameteri	void	GLuint sampler, GLenum pname, GLint param	0
gles	1	samplerParameterf	void	GLuint sampler, GLenum pname, GLfloat param	0
gles	1	framebufferTextureLayer	void	GLenum target, GLenum attachment, GLuint texture, GLint level, GLint layer	0
gles	1	renderbufferStorageMultisample	void	GLenum target, GLsizei samples, GLenum internal_format, GLsizei width, GLsizei height	0
gles	1	blitFramebuffer	void	GLint src_x0, GLint src_y0, GLint src_x1, GLint src_y1, GLint dst_x0, GLint dst_y0, GLint dst_x1, GLint dst_y1, GLbitfield mask, GLenum filter	0
gles	1	invalidateFramebuffer	void	GLenum target, GLsizei count, const GLenum *attachments	0
gles	1	drawBuffers	void	GLsizei n, const GLenum *bufs	0
gles	1	readBuffer	void	GLenum src	0
gles	1	clearBufferfv	void	GLenum buffer, GLint draw_buffer, const GLfloat *value	0
gles	1	clearBufferiv	void	GLenum buffer, GLint draw_buffer, const GLint *value	0
gles	1	clearBufferuiv	void	GLenum buffer, GLint draw_buffer, const GLuint *value	0
gles	1	clearBufferfi	void	GLenum buffer, GLint draw_buffer, GLfloat depth, GLint stencil	0
gles	1	genQueries	void	GLsizei n, GLuint *ids	0
gles	1	deleteQueries	void	GLsizei n, const GLuint *ids	0
gles	1	beginQuery	void	GLenum target, GLuint id	0
gles	1	endQuery	void	GLenum target	0
gles	1	getQueryObjectuiv	void	GLuint id, GLenum pname, GLuint *params	0
gles	1	fenceSync	GLsync	GLenum condition, GLbitfield flags	0
gles	1	clientWaitSync	GLenum	GLsync sync, GLbitfield flags, GLuint64 timeout	0
gles	1	waitSync	void	GLsync sync, GLbitfield flags, GLuint64 timeout	0
gles	1	deleteSync	void	GLsync sync	0
gles	1	beginTransformFeedback	void	GLenum primitive_mode	0
gles	1	endTransformFeedback	void	void	0
gles	1	transformFeedbackVaryings	void	GLuint program, GLsizei count, const GLchar *const *varyings, GLenum buffer_mode	0
gles	1	getProgramBinary	void	GLuint program, GLsizei buf_size, GLsizei *length, GLenum *binary_format, void *binary	0
gles	1	programBinary	void	GLuint program, GLenum binary_format, const void *binary, GLsizei length	0
