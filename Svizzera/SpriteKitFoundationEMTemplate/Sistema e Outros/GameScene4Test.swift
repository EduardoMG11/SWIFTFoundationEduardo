//
//  GameScene4Test.swift
//  SpriteKitFoundationEMTemplate
//
//  Created by Ricardo Almeida Venieris on 27/07/25.
//

import SpriteKit
import GameplayKit
import SwiftUI

class GameScene4Test: SKScene {
        
    
    
    //  JOGO DODINO
    //-----------------------
    // O Jogo Funciona apenas com o celular deitado
    // Adicionar 3 tipos de elementos
        // Personagem
            // Pula verticalmente
                // Adicionar um corpo físico ao personagem
                    // Fazer esse corpo físico não atravessar o chão
                // Ao tocar na tela
                    // Adicionamos um impulso ao personagem, suficiente para ele pular 1.5x do próprio tamanho
            // Corre
                // Personagem possui 2 frames de animação de corrida
                // trocar as imagens do personagem a cada 0.2 segundos
            // Ao Colidir com um obstáculo, perde o jogo
                // parar a movimentação do cenário
                // parar a movimentação do Personagem
                // Mostrar mensagem de Game Over
        // Cenário
    
    var cenario:Cenario!
    
        // Obstáculos
            // Adicionar um corpo físico ao obstáculo
            // Temos 4 obstáculos diferentes
            // A cada 0.5 segundo
                // Adiciona um obstáculo aleatório ao cenário
                //
    
    
    
    override func didMove(to view: SKView) {
        
        self.anchorPoint = .init(x: 0.5, y: 0.5)
        print(view.frame.size)
        
        // Colocar o cenário na tela
        cenario = Cenario(screenFrame: self.frame)
        addChild(cenario)

        
    }
    
    

    /// O Deslocamento do nó funciona
    var touchedNode: SKNode?
    var initialTouchedPosition: CGPoint?
    var initialNodePosition: CGPoint?
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        guard let node = nodes(at: location).first else { return }
        
        touchedNode = node
        initialTouchedPosition = location
        initialNodePosition = node.position
    }
    
    
    
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        
        guard let node = nodes(at: location).first else { return }
        
        guard let initialNodePosition = initialNodePosition,
              let initialTouchedPosition = initialTouchedPosition,
              let touchedNode = touchedNode else { return }
        
        touchedNode.position = initialNodePosition +
                            (location - initialTouchedPosition)
        
        
        
    }
    
    
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        
    }
    
}







#Preview {
    ContentView(sceneClass: GameScene4Test.self)
}
