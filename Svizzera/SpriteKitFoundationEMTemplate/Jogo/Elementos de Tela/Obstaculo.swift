//
//  Obstaculo.swift
//  SpriteKitFoundationEMTemplate
//
//  Created by Ricardo Almeida Venieris on 27/07/25.
//

// OBS: Iniciei esse arquivo copiando todo o conteúdo do Personagem e fui ajustando o que foi necessário

import Foundation
import SpriteKit
import SwiftUI

// Obstáculos
    // Adicionar um corpo físico ao obstáculo
    // Temos 5 obstáculos diferentes
    // A cada 0.5 segundo
        // Adiciona um obstáculo aleatório ao cenário
        //



class Obstaculo: SKSpriteNode {
    
    /// Precisamos do cenário para pegar alguns parâmetros
    let cenario: Cenario
    
    /// Deixamos parametrizado a velocidade de movimento
    var panSpeed: TimeInterval {Cenario.panSpeed }
    
    /// Precisamos saber antecipadamente qual o tamanho e posição da tela para colocar o personagem no lugar certo
    var screenFrame:CGRect {cenario.screenFrame }
    
    /// Lista de imagens de obstáculos a partir das imagens
    /// Não vamos usar nesse exemplo, pos precisamos do nome de algumas imagens
    let images:[UIImage] = [#imageLiteral(resourceName: "obst_aviao"), #imageLiteral(resourceName: "obst_borracha2"), #imageLiteral(resourceName: "obst_borracha1")]
    
    /// Lista dos nomes imagens de obstáculos a partir das imagens
    let imageNames: [String] = ["pedra", "cervo", "arvore"]
    
    var arvore:String { imageNames[2] }
    

    /// Construindo o Obstáculo
    init(cenario: Cenario) {
        /// Inicia as variaveis locais com parâmetro(s) passado(s)
        self.cenario = cenario

        /// Escolhe um nome de imagem aleatória.
        /// Se não conseguir, a App deve parar, pois a lista de nomes está vazia.
        guard let chosenName = imageNames.randomElement() else {
            fatalError("Não foi possível carregar uma imagem de obstáculo")
        }
        
        /// Cria uma textura com o a imagem de nome sorteado
        let texture = SKTexture(imageNamed: chosenName)
        
        /// captura o tamanho dessa textura
        let size = texture.size()

        /// ajusta a proporção da textura
        let scale = 0.3
       
        
        /// Constrói o nó, com a textura e do tamanho da textura e partir de um construtor padrão de meu pai (SKSpriteNode)
        super.init(texture: texture, color: .clear, size: size)

        /// Configura propriedades do nó
            /// Não Iremos interagir diretamente com o obstácuo
        isUserInteractionEnabled = false
            /// guardamos o nome do obstaculo
        self.name = "obstaculo"

        /// Adiciona o corpo físico do obstaculo
        self.physicsBody = criaPhysicsBody(size: size)

        /// Ajusta a escala do nó
        setScale(scale)

            /// posiciona o obstaculo
        posiciona()
        
        /// Inicia movimento do obstáculo
        /// Para simplificar usaremos o panSpeed do cenário
        iniciaMovimento()
    }
    
    func posiciona() {
        /// descobre qual o tamanho da tela
        var xpossivel = CGFloat.random(in: (screenFrame.minX + 35 )..<(screenFrame.maxX - 50))
        /// Posiciona o nó alinhando seu início com o fim da tela
        self.position.x =  xpossivel// screenFrame.maxX + frame.width
        
        /*
         screenFrame.maxX ==> Ponto inicial à direita da tela
         frame.width ==> O próprio tamanho, para alinhar-se após o fim da tela
         */
        /// Inicia no alto, para o efeito de "cair" no início.
        self.position.y = screenFrame.maxY + frame.height
    }
    
    func criaPhysicsBody(size: CGSize) -> SKPhysicsBody {
        /// Cria um physicsBody retângulo com o tamanho fornecido
        ///
        guard let texture else {return SKPhysicsBody()}
        
        let physicsBody = SKPhysicsBody(texture: texture, size: size)
        
        
        
        /// Faz esse corpo estático (não é afetado por física, colisões, etc.)
        physicsBody.isDynamic = false
        
        /// Esse corpo é afetado pela gravidade
        /// Apenas se não for um avião
       
        physicsBody.affectedByGravity = false
        
        
        /// Ajusta a massa dos obstáculos para que eles empurrem mais o personagem
        physicsBody.mass = 50
        
        
        /// A categoria para mapeamento de contatos é 2
        physicsBody.categoryBitMask = 2
        
        /// Ele entra em contato (trigger) com objetos de categoryBitMask = 1
        physicsBody.contactTestBitMask = 1

        /// Ele colide (física) com objetos de categoryBitMask = 2 ou 16
        physicsBody.collisionBitMask = 1 

        return physicsBody
    }
    
    func iniciaMovimento() {
        /// Para facilitar a lógica, copiei o movimento do cenário, buscando manter a mesma velocidade
        /// Outra abordagem seria fazer este nó ser filho do cenário, mas a abordagem de animação do cenário infinito não permite que isso seja feito.
        /// Ao final da animação,

        ///se o objeto for avião, move até a posição de voo
        let movimentoCimaBaixo = SKAction.moveBy(x: 0, y: -cenario.qntdMovimento-100,
                                                duration: panSpeed)
        let removeDaCena = SKAction.removeFromParent()

        // Ao sair da tela, remove da cena
        /// não remover da cena implica em manter o nó em memória, mesmo sem ele estar em cena.
        /// ... uma hora a memória acaba :D
        let sequencia = SKAction.sequence([movimentoCimaBaixo, removeDaCena])

        run(sequencia)
        


    }
    
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

}



#Preview {
    ContentView(sceneClass: GameScene.self)
}

