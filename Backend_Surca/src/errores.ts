/** Error que la API le explica a la persona, con su código HTTP. */
export class ErrorApi extends Error {
  constructor(
    readonly status: 400 | 401 | 403 | 404 | 409 | 503,
    mensaje: string,
    readonly detalle: Record<string, number> = {},
  ) {
    super(mensaje);
    this.name = 'ErrorApi';
  }
}
