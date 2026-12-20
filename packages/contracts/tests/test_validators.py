from typing import Annotated

import pytest
from limitwise_contracts.validators import catch
from pydantic import BaseModel, ValidationError


class Memo(BaseModel):
    """Modelo de juguete: un campo crítico y dos accesorios con catch."""

    decision: str
    summary: Annotated[str, catch(str)] = "sin resumen"
    risks: Annotated[list[str], catch(list)] = []


def test_valid_value_passes_unchanged() -> None:
    """Valida un informe con todos los campos correctos.

    Demuestra que catch() no interviene cuando no hace falta: no altera los valores buenos.
    """
    memo = Memo.model_validate({"decision": "REFER", "summary": "ok", "risks": ["a"]})

    assert memo.summary == "ok"
    assert memo.risks == ["a"]


def test_invalid_value_uses_fallback() -> None:
    """Valida un informe con dos campos accesorios del tipo equivocado (un número y un texto).

    Demuestra que catch() sustituye cada valor inválido por su fallback ("" y [])
    en lugar de rechazar el informe entero.
    """
    memo = Memo.model_validate({"decision": "REFER", "summary": 123, "risks": "no es lista"})

    assert memo.summary == ""
    assert memo.risks == []


def test_missing_field_uses_default_not_fallback() -> None:
    """Valida un informe al que le falta un campo accesorio.

    Demuestra la diferencia entre default y catch: si el campo falta actúa el default;
    catch solo actúa cuando el campo está pero es inválido.
    """
    memo = Memo.model_validate({"decision": "REFER"})

    # El default ("sin resumen") y el fallback de catch ("") son distintos a propósito.
    assert memo.summary == "sin resumen"


def test_critical_field_without_catch_still_fails() -> None:
    """Valida un informe con el campo crítico inválido y otro sin el campo crítico.

    Demuestra que los campos sin catch siguen fallando: en un campo crítico
    no se inventa un valor, se rechaza el informe para que se reintente.
    """
    with pytest.raises(ValidationError):
        Memo.model_validate({"decision": 999})

    with pytest.raises(ValidationError):
        Memo.model_validate({"summary": "falta decision"})
