//
//  Personagem.swift
//  SpriteKitFoundationEMTemplate
//
//  Created by Ricardo Almeida Venieris on 27/07/25.
//

// OBS: Iniciei esse arquivo copiando todo o conteúdo do Cenário e fui ajustando o que for necessário

import Foundation
import SpriteKit
import SwiftUI

// Personagem
    // Pula verticalmente
        // Adicionar um corpo físico ao personagem
            // Fazer esse corpo físico não atravessar o chão
        // Ao tocar na tela
            // Adicionamos um impulso ao personagem, suficiente para ele pular 1.5x do próprio tamanho
    // Corre
        // Personagem possui 2 frames de animação de corrida
        // trocar as imagens do personagem a cada 0.2 segundos
    // Ao tocar no personagem ele solta um tiro
    // Ao Colidir com um obstáculo, perde o jogo
        // parar a movimentação do cenário
        // parar a movimentação do Personagem
        // Mostrar mensagem de Game Over

class Personagem: SKSpriteNode {
    
    let animationSpeed:TimeInterval = 0.15
    var posicaoInicial:CGPoint?
    
    /// Precisamos saber antecipadamente qual o tamanho e posição da tela para colocar o personagem no lugar certo
    let screenFrame:CGRect
    
    /// Construindo o Personagem
    init(screenFrame:CGRect) {
        /// Inicia as variaveis locais com parâmetro(s) passado(s)
        self.screenFrame = screenFrame

        ///  Cria uma lista de texturas do personagem, que será usada na animação
        let textures = [SKTexture(imageNamed: "personagem")]
        
        /// Cria uma textura com o personagem
        let texture = textures[0] // podemos pegar qualqer textura da lista para as animações
        
        /// captura o tamanho dessa textura
        let size = texture.size()

        /// calcula a proporção da textura
        let scale = 0.25
        
        /// Constrói o nó, com a textura e do tamanho da textura e partir de um construtor padrão de meu pai (SKSpriteNode)
        super.init(texture: texture, color: .clear, size: size)

        /// Configura propriedades do nó
            /// Iremos interagir diretamente com o personagem
        isUserInteractionEnabled = true
        
        self.name = "personagem"

        /// Adiciona o corpo físico do personagem
        self.physicsBody = criaPhysicsBody(size: size)

        /// Ajusta a escala do nó
        setScale(scale)

            /// posiciona o personagem
        posiciona()
        
        iniciaAnimacao(com: textures)

    }
    
    func posiciona() {
        /// descobre qual o tamanho da tela
        
        /// Posiciona o nó alinhando seu início com o início da tela, deixando uma margem
        self.position.x = screenFrame.minX + frame.width/2 + 40
        
        /*
         screenFrame.minX ==> Ponto inicial à esqueda da tela
         frame.width/2 ==> Metade do próprio tamanho, para alinhar-se ao início da tela
         + 40 ==> respiro à esquera (margem) de 40 pontos
         */
        /// Inicia no alto, para o efeito de "cair" no início.
        self.position.y = screenFrame.maxY + frame.height
    }
    
    func criaPhysicsBody(size: CGSize) -> SKPhysicsBody {
        /// Cria um physicsBody retângulo com o tamanho fornecido
        guard let texture else {return SKPhysicsBody()}
        
        let physicsBody = SKPhysicsBody(texture: texture, size: size)
                
        /// Faz esse corpo dinâmico (é afetado por física, colisões, etc.)
        physicsBody.isDynamic = true
        
        /// Esse corpo é afetado pela gravidade
        physicsBody.affectedByGravity = true
        
        /// Esse corpo não rotaciona
        physicsBody.allowsRotation = false
        
        /// A categoria para mapeamento de contatos é 1
        physicsBody.categoryBitMask = Categoria.personagem
        
        /// Ele entra em contato (trigger) com objetos de categoryBitMask = 2
        physicsBody.contactTestBitMask = Categoria.obstaculo

        /// Ele colide (física) com objetos de categoryBitMask = 2 ou 16
        physicsBody.collisionBitMask = Categoria.obstaculo + Categoria.chao

        return physicsBody
    }
    
    func iniciaAnimacao(com textures: [SKTexture]) {
        run(SKAction.repeatForever(
            SKAction.animate(with: textures,
                             timePerFrame: animationSpeed)
        ))
    }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesMoved(touches, with: event)
        guard let touch = touches.first else { return }
        guard let parentScene = scene else {return}
        let location = touch.location(in: parentScene)
        self.position = CGPoint(x: location.x, y: self.position.y)
        if self.contains(location){
            self.position = CGPoint(x: location.x, y: self.position.y)
        }
        
    }
    
    
    


    
    
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

}



#Preview {
    ContentView(sceneClass: GameScene.self)
}

