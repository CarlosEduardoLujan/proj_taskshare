package com.projeto.taskshare.repository;

import com.projeto.taskshare.model.Usuario;
import org.springframework.data.jpa.repository.JpaRepository;

public interface UsuarioRepository extends JpaRepository<Usuario, Long> {
}