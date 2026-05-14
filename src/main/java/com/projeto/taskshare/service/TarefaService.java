package com.projeto.taskshare.service;

import com.projeto.taskshare.enums.StatusTarefa;
import com.projeto.taskshare.model.Tarefa;
import com.projeto.taskshare.model.Usuario;
import com.projeto.taskshare.repository.TarefaRepository;
import com.projeto.taskshare.repository.UsuarioRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Objects;

@Service
public class TarefaService {

    @Autowired
    private TarefaRepository tarefaRepository;

    @Autowired
    private UsuarioRepository usuarioRepository;

    public List<Tarefa> listarTodas() {
        return tarefaRepository.findAll();
    }

    public Tarefa salvar(Tarefa tarefa) {
        return tarefaRepository.save(tarefa);
    }

    public Tarefa compartilhar(Long tarefaId, Long amigoId) {
        // Buscamos a tarefa e o amigo no banco. Se não achar, lança erro.
        Tarefa tarefa = tarefaRepository.findById(tarefaId)
                .orElseThrow(() -> new RuntimeException("Tarefa não encontrada"));

        Usuario amigo = usuarioRepository.findById(amigoId)
                .orElseThrow(() -> new RuntimeException("Usuário não encontrado"));

        boolean jaCompartilhada = tarefa.getAmigos().stream()
                .anyMatch(usuario -> Objects.equals(usuario.getId(), amigoId));

        if (!jaCompartilhada) {
            tarefa.getAmigos().add(amigo);
        }

        return tarefaRepository.save(tarefa);
    }

    @Transactional
    public Tarefa atualizarStatus(Long tarefaId, StatusTarefa status) {
        if (status == null) {
            throw new IllegalArgumentException("Status da tarefa e obrigatorio");
        }

        Tarefa tarefa = tarefaRepository.findById(tarefaId)
                .orElseThrow(() -> new RuntimeException("Tarefa nao encontrada"));

        tarefa.setStatus(status);
        return tarefaRepository.save(tarefa);
    }
}
