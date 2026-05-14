package com.projeto.taskshare.controller;

import com.projeto.taskshare.dto.AtualizarStatusTarefaRequest;
import com.projeto.taskshare.model.Tarefa;
import com.projeto.taskshare.service.TarefaService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/tarefas")
@CrossOrigin("*") // Mantido para resolver o erro de CORS no Flutter Web
public class TarefaController {

    @Autowired
    private TarefaService tarefaService;

    // --- NOVO MÉTODO (O que estava faltando para o Flutter) ---
    @GetMapping
    public List<Tarefa> listar() {
        return tarefaService.listarTodas();
    }

    @PostMapping
    public Tarefa criar(@RequestBody Tarefa tarefa) {
        return tarefaService.salvar(tarefa);
    }

    @PutMapping("/{tarefaId}/compartilhar/{amigoId}")
    public Tarefa compartilhar(@PathVariable Long tarefaId, @PathVariable Long amigoId) {
        return tarefaService.compartilhar(tarefaId, amigoId);
    }

    @PatchMapping("/{tarefaId}/status")
    public Tarefa atualizarStatus(
            @PathVariable Long tarefaId,
            @RequestBody AtualizarStatusTarefaRequest request
    ) {
        return tarefaService.atualizarStatus(tarefaId, request.status());
    }
}
