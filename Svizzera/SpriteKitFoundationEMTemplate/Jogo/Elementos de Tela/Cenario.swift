//
//  Cenario.swift
//  SpriteKitFoundationEMTemplate
//
//  Created by Ricardo Almeida Venieris on 27/07/25.
//

import Foundation
import SpriteKit
import SwiftUI

// Cenário

class Cenario: SKSpriteNode {
    /// Deixamos parametrizado a velocidade de movimento
    static let panSpeed: TimeInterval = 2.0

    /// Precisamos saber antecipadamente qual o tamanho e posição da tela para colocar o cenário no lugar certo
    let screenFrame: CGRect

    // A quantidade de movimento que define a altura de cada "segmento" do cenário
    let qntdMovimento: CGFloat // Agora ela representa a altura de um segmento de rolagem.

    // Os dois nós de fundo para criar o loop
    private var backgroundNode1: SKSpriteNode!
    private var backgroundNode2: SKSpriteNode!
    

    /// Construindo o Cenário
    init(screenFrame: CGRect) {
        /// Inicia as variaveis locais com parâmetro(s) passado(s)
        self.screenFrame = screenFrame

        // Define a quantidade de movimento como a altura da tela (ou do segmento de rolagem)
        self.qntdMovimento = screenFrame.height // Cada "passo" de rolagem é a altura da tela.
        
        let size = screenFrame.size

        // O nó Cenario em si pode ser transparente e do tamanho da tela,
        // já que os backgrounds serão filhos e farão a rolagem.
        super.init(texture: nil, color: .clear, size: size)

        /// Configura propriedades do nó
        isUserInteractionEnabled = false

        /// Cria e configura os dois nós de fundo usando qntdMovimento
        setupBackgroundNodes()

        /// Adiciona o chão
        adicionaChao()

        /// Inicia o movimento do cenário
        iniciaMovimento()
    }

    private func setupBackgroundNodes() {
        let texture = SKTexture(imageNamed: "fundo") // Use sua imagem original, se ela for "loopable"
        let aspectRatio = texture.size().width / texture.size().height

        // A altura de cada nó de fundo será definida por qntdMovimento
        let nodeHeight = qntdMovimento
        let nodeWidth = nodeHeight * aspectRatio
        let nodeSize = CGSize(width: nodeWidth, height: nodeHeight)

        // Primeiro nó de fundo, posicionado no centro da tela
        backgroundNode1 = SKSpriteNode(texture: texture, size: nodeSize)
        backgroundNode1.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        backgroundNode1.position = CGPoint(x: screenFrame.midX, y: screenFrame.midY)
        self.addChild(backgroundNode1)

        // Segundo nó de fundo, posicionado logo acima do primeiro
        backgroundNode2 = SKSpriteNode(texture: texture, size: nodeSize)
        backgroundNode2.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        // Posicionamos o segundo nó acima do primeiro para que a rolagem o traga "para baixo"
        backgroundNode2.position = CGPoint(x: screenFrame.midX, y: screenFrame.midY + nodeHeight)
        self.addChild(backgroundNode2)
    }

    func adicionaChao() {
        /// Cria o nó do chão
        let node = SKSpriteNode(color: .clear, size: .init(width: screenFrame.width, height: 1))

        /// Posiciona no fundo da tela (independentemente da rolagem do cenário)
        node.position = CGPoint(x: 0, y: (screenFrame.minY+50))

        /// Adiciona ao nó principal do cenário
        self.addChild(node)

        /// Cria o tamanho do corpo físico
        var bodySize = node.frame.size
        /// Ajusta esse tamanho, se for o caso. Para nosso chão vamos querer que os elementos fiquem entre as duas linhas superiores
        node.size.width = self.frame.width
        
        // Adicionar um corpo físico ao chão do cenário
        let physicsBody = criaPhysicsBody(size: bodySize)
        node.physicsBody = physicsBody
    }

    func criaPhysicsBody(size: CGSize) -> SKPhysicsBody {
        /// Cria um physicsBody retângulo com o tamanho fornecido
        let physicsBody = SKPhysicsBody(rectangleOf: size)

        /// Faz esse corpo estático (não é afetado por física, colisões, etc.)
        physicsBody.isDynamic = false

        /// Esse corpo não é afetado pela gravidade
        physicsBody.affectedByGravity = false

        /// A categoria para mapeamento de contatos e colisões
        physicsBody.categoryBitMask = 0x1 << 4
        physicsBody.contactTestBitMask = 0
        physicsBody.collisionBitMask = 0x1 << 0

        /**
         O que significam esses números?
             As categorias, precisam ser potências de 2 (1, 2, 4, 8, 16, ...)
             - 0 == Não mapeia
         - categoryBitMask = 16        ==> Minha própria categoria
         - contactTestBitMask = 0      ==> Faço contato com elementos dessa categoria
         - collisionBitMask = 1        ==> colido, via física, com elementos dessa categoria

             - Contato é um trigger. Aciona a função did
         */
        return physicsBody
    }

    func iniciaMovimento() {
        // A distância que cada nó precisa se mover (altura da tela)
        let moveDistance = qntdMovimento // Isso é screenFrame.height e também a altura do seu nó.
        let duration = Cenario.panSpeed

        // Ação de mover para baixo
        let moveDown = SKAction.moveBy(x: 0, y: -moveDistance, duration: duration)

        // Ação de resetar a posição para o topo:
        // Move o nó para cima por duas vezes a altura de um segmento.
        // Isso garante que ele se posicione acima do outro nó, pronto para a próxima rolagem.
        let resetPosition = SKAction.moveBy(x: 0, y: moveDistance, duration: 0)

        // Sequência de movimento e reset
        let sequence = SKAction.sequence([moveDown, resetPosition])
        let repeatForever = SKAction.repeatForever(sequence)

        // Aplica a ação a ambos os nós de fundo
        backgroundNode1.run(repeatForever, withKey: "backgroundScroll1")
        backgroundNode2.run(repeatForever, withKey: "backgroundScroll2")
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

#Preview {
    ContentView(sceneClass: GameScene.self)
}
