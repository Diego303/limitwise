from collections.abc import Callable
from typing import Any

from pydantic import ValidationError, WrapValidator


def catch(fallback: Callable[[], Any]) -> WrapValidator:
    """Si el valor existe pero es inválido, usa el fallback en vez de fallar.

    Existe para los campos accesorios de los informes del agente: un resumen
    mal formado no debe tirar un informe entero. Uso:

        summary: Annotated[str, catch(str)] = ""
    """

    def _validate(value: Any, handler: Callable[[Any], Any]) -> Any:
        try:
            return handler(value)
        except ValidationError:
            return fallback()

    return WrapValidator(_validate)
