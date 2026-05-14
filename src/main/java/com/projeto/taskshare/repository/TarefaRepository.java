package com.projeto.taskshare.repository;

import com.projeto.taskshare.model.Tarefa;
import org.springframework.data.jpa.repository.JpaRepository;

public interface TarefaRepository extends JpaRepository<Tarefa, Long> {
}