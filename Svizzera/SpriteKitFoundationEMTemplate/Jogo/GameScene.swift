//
//  GameScene.swift
//  SpriteKitFoundationTemplate
//
//  Created by Ricardo Almeida Venieris on 22/07/25.
//
//
//
// OBS:
// Neste exemplo vou misturar português com inglês para ficar fácil de indentificarmos elementos criados por nós.
// Em programação profissional convencionamos usar apenas inglês o tempo todo (para nomes de Tipos, variáveis, funções, etc.).

import SpriteKit
import GameplayKit
import SwiftUI

class GameScene: SKScene, SKPhysicsContactDelegate {
    
    // OBS: Ajustado para usar 'currentLives' para o controle das vidas. 'highScore' agora é 'initialLives'.
    static var initialLives:Int = 3 // OBS: Vidas iniciais para o jogo
    var livesLabel = SKLabelNode(text: "Vidas: \(GameScene.initialLives)") // OBS: O nome foi ajustado para 'livesLabel'

    var scoreLabel = SKLabelNode()
    var score:Int = 0 {
        didSet {
            scoreLabel.text = "Francos: \(score)"
            // OBS: As posições das labels agora são gerenciadas por uma função dedicada 'updateUIPosition()'
        }
    }
    
    // OBS: Nova propriedade para gerenciar as vidas atuais
    var currentLives: Int = GameScene.initialLives {
        didSet {
            livesLabel.text = "Vidas: \(currentLives)" // OBS: Atualiza o texto da label de vidas
            if currentLives <= 0 {
                gameOver() // OBS: Chama gameOver se as vidas acabarem
            }
        }
    }
    
    var jogoRolando:Bool = true

    // controle de arraste
    private var selectedNode: SKNode?
    private var touchOffset = CGPoint.zero
    private var wasPhysicsDynamic: Bool = true
    
        // Personagem
    var personagem:Personagem!
        // Cenário
    var cenario:Cenario!
    var obstaculo:Obstaculo!
    
    // Obstáculos
        // Adiciona um obstáculo aleatório ao cenário a cada tempo aleatório por volta de 0.5 segundos
    func começaAAdicionarObstaculos() {
        guard jogoRolando else { return }
            
        let intervaloAleatorio = TimeInterval.random(in: 0.8...1.7)
            
        DispatchQueue.main.asyncAfter(deadline: .now() + intervaloAleatorio) {
            guard self.jogoRolando else { return }
            
            let obstaculo = Obstaculo(cenario: self.cenario)
            self.addChild(obstaculo)
            self.começaAAdicionarObstaculos()
        }
    }
    func adicionarColetavel() {
        guard jogoRolando else { return }
            
        let intervaloAleatorio = TimeInterval.random(in: 0.8...1.7)
            
        DispatchQueue.main.asyncAfter(deadline: .now() + intervaloAleatorio) {
            guard self.jogoRolando else { return }
            
            let coletavel = Coletavel(cenario: self.cenario)
            self.addChild(coletavel)
            self.adicionarColetavel()
        }
    }
    


    let manHit = SKAction.playSoundFileNamed("ManHit.m4a", waitForCompletion: true)
    let grito = SKAction.playSoundFileNamed("WilHelmScreamSound.m4a", waitForCompletion: true)
    
    let obstacleHit = SKAction.playSoundFileNamed("clap.m4a", waitForCompletion: true)

    override func didMove(to view: SKView) {
        /// Define que esta classe é quem vai tratar de contatos entre corpos
        physicsWorld.contactDelegate = self
            
        /// Define que o ponto zero do plano que representa onde os elementos ficam é o meio da tela
        self.anchorPoint = .init(x: 0.5, y: 0.5)
    
        // Colocar o cenário na tela
        cenario = Cenario(screenFrame: self.frame)
        addChild(cenario)
            
        // Colocar o personagem na tela
        personagem = Personagem(screenFrame: self.frame)
        personagem.name = "personagem"
        addChild(personagem)
        personagem.position.y = 51
            
        setupUILabels()
            
        começaAAdicionarObstaculos()
        adicionarColetavel()
        
    }
    
    
    
    func setupUILabels() {
        score = 0
        scoreLabel.fontSize = 30
        scoreLabel.fontColor =  .gray
        scoreLabel.fontName = "SFProText-Bold"
        scoreLabel.zPosition = 100
        addChild(scoreLabel)

        currentLives = GameScene.initialLives
        livesLabel.fontSize = 30
        livesLabel.fontColor =  .gray
        livesLabel.fontName = "SFProText-Bold"
        livesLabel.zPosition = 100
        addChild(livesLabel)
        
        updateUIPosition()
    }
    
    // OBS: Função centralizada para atualizar a posição das labels de UI
    func updateUIPosition() {
        scoreLabel.position.y = self.frame.maxY - 75
        scoreLabel.position.x = self.frame.minX + 100
        
        livesLabel.position.y = self.frame.maxY - 75
        livesLabel.position.x = self.frame.maxX - 100 // OBS: Ajustado para melhor espaçamento à direita
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
            guard let touch = touches.first else { return }
            let location = touch.location(in: self)
            guard let node = nodes(at: location).first else { return }
            if jogoRolando {
               
                
            } else {
                gotoNextScene()
            }
        }
        


    var frameCounter:Int = 0
    override func update(_ currentTime: TimeInterval) {
        /// se o jogo não está rolando não faz nada
        guard jogoRolando else { return }
            
        /// roda uma vez a cada 10 frames
        frameCounter = (frameCounter + 1) % 10
        guard frameCounter == 0 else { return }
        
        // se o personagem sair da tela, game over.
        // OBS: Condição para Game Over se o personagem sair da tela à esquerda. Avalie se ainda é relevante.
        if (personagem.frame.minX + personagem.frame.width)  < self.frame.minX {
            // gameOver() // OBS: Descomente se esta for uma condição desejada de Game Over
            // return
        }
        
        // OBS: Chama updateUIPosition para garantir que as labels mantenham a posição
        updateUIPosition()
            
    }
    
    func didBegin(_ contact: SKPhysicsContact) {
        // OBS: Identifica os nós envolvidos na colisão
        let nodeA = contact.bodyA.node
        let nodeB = contact.bodyB.node
        
        // OBS: Helper para encontrar o obstáculo no contato
        let obstaculo: SKNode?
        if nodeA?.name == "obstaculo" {
            obstaculo = nodeA
        } else if nodeB?.name == "obstaculo" {
            obstaculo = nodeB
        } else {
            obstaculo = nil
        }

        // OBS: Helper para encontrar o personagem no contato
        let personagemContact: Personagem?
        if nodeA?.name == personagem.name {
            personagemContact = nodeA as? Personagem
        } else if nodeB?.name == personagem.name {
            personagemContact = nodeB as? Personagem
        } else {
            personagemContact = nil
        }
        
        // Coletável
        let coletavel: SKNode?
        if nodeA?.name == "coletavel" {
            coletavel = nodeA
        } else if nodeB?.name == "coletavel" {
            coletavel = nodeB
        } else {
            coletavel = nil
        }

        /// Se acertou o personagem ativa o hit
        if let char = personagemContact, let obs = obstaculo { // OBS: Usando 'char' e 'obs' para clareza
            char.run(manHit) // OBS: Toca o som de hit para o personagem
            
            // OBS: Diminui as vidas quando o personagem colide com um obstáculo
            currentLives -= 1
            
            // OBS: Remove o obstáculo após a colisão com o personagem
            obs.removeFromParent()
        }
        
        if let _ = personagemContact, let coleta = coletavel {
            score += 10
            coleta.removeFromParent()
        }
    }
    
    func aumentaFranco() {
        
    }
    
    func gameOver() {
            
        //Adiciona a Mensagem Game Over
        addLabelGameOver()
        addLabelToqueNaTela()

        // Para o jogo
        jogoRolando = false
        
        // OBS: Para todas as ações dos nós na cena para pausar os elementos do jogo
        for child in children {
            child.removeAllActions()
        }
        
        personagem.run(grito) { // OBS: Toca o som de grito
            // self.pause() // OBS: O método pause() pode ser chamado aqui se desejar pausar a cena inteira
            self.personagem.physicsBody?.isDynamic = false // OBS: Opcional: Para o personagem de responder à física
        }
    }
        
    func addLabelGameOver() {
        let label = SKLabelNode(text: "GAME OVER")
        label.fontSize = 50
        label.fontColor =  .red
        label.fontName = "SFPro"
        label.position.y = 22 // OBS: Posicionada no centro horizontalmente (devido ao anchorPoint), e ligeiramente acima do centro vertical
        label.zPosition = 200 // OBS: Garante que esteja no topo de tudo
        addChild(label)
    }
        
    func addLabelToqueNaTela() {
        let label = SKLabelNode(text: "Toque na tela para começar")
        label.fontSize = 30
        label.fontColor =  .brown
        label.fontName = "SFPro"
        label.position.y = -12 // OBS: Posicionada no centro horizontalmente, abaixo da label GAME OVER
        label.zPosition = 200 // OBS: Garante que esteja no topo
        addChild(label)
    }

        
    func gotoNextScene() {
        guard let view else { return }
        let nextScene = GameScene(size: self.size)
        nextScene.scaleMode = .aspectFill
        view.presentScene(nextScene, transition: SKTransition.fade(withDuration: 1.0))

    }

}

#Preview {
    ContentView()
}
