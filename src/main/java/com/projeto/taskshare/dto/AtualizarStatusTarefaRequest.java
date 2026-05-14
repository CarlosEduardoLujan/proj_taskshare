package com.projeto.taskshare.dto;

import com.projeto.taskshare.enums.StatusTarefa;

public record AtualizarStatusTarefaRequest(StatusTarefa status) {
}
