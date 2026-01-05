require "csv"

ARQUIVO = "dados.csv"

class Pessoa
  attr_reader :nome, :idade, :email

  def initialize(nome, idade, email)
    raise "Nome inválido" if nome.strip.empty?
    raise "Idade inválida" if idade.to_i <= 0
    raise "Email inválido" unless email.include?("@")

    @nome = nome
    @idade = idade.to_i
    @email = email
  end

  def maior_de_idade?
    @idade >= 18
  end
end

class ImportadorCSV
  def initialize(arquivo)
    @arquivo = arquivo
    @pessoas = []
  end

  def importar
    raise "Arquivo não encontrado" unless File.exist?(@arquivo)

    CSV.foreach(@arquivo, headers: true) do |row|
      @pessoas << Pessoa.new(
        row["nome"],
        row["idade"],
        row["email"]
      )
    end
  end

  def relatorio
    puts "Total de registros: #{@pessoas.size}"
    puts "Maiores de idade: #{@pessoas.count(&:maior_de_idade?)}"
    puts "Menores de idade: #{@pessoas.count { |p| !p.maior_de_idade? }}"
  end

  def listar
    @pessoas.each do |p|
      puts "#{p.nome} | #{p.idade} | #{p.email}"
    end
  end
end

begin
  importador = ImportadorCSV.new(ARQUIVO)
  importador.importar
  importador.listar
  puts
  importador.relatorio
rescue => e
  puts "Erro: #{e.message}"
end
