package com.projeto.taskshare.model;

import com.projeto.taskshare.enums.StatusTarefa;
import jakarta.persistence.*;
import lombok.Data;
import java.util.ArrayList;
import java.util.List;

@Entity
@Data
public class Tarefa {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String titulo;
    private String descricao;

    @Enumerated(EnumType.STRING)
    private StatusTarefa status = StatusTarefa.PENDENTE;

    @ManyToOne
    private Usuario dono;

    @ManyToMany
    private List<Usuario> amigos = new ArrayList<>();

    // Deixe o Lombok cuidar dos getters e setters dinamicamente!
}
