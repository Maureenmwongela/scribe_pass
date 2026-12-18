
class MockAiEvaluator
    CRITERIA_WEIGHTS = {
      relevance: 30,
      instruction_compliance: 30,
      clarity_and_organization: 20,
      grammar_and_language: 20
    }.freeze

    STOP_WORDS = %w[
      about above after again against all also am an and any are
      as at be because been before being below between both but
      by can could did do does doing down during each few for
      from further had has have having he her here hers herself
      him himself his how i if in into is it its itself just
      me more most my myself no nor not of off on once only or
      other our ours ourselves out over own same she should so
      some such than that the their theirs them themselves then
      there these they this those through to too under until up
      very was we were what when where which while who whom why
      will with would you your yours yourself yourselves
      write explain discuss describe analyse analyze identify
      outline provide give assignment task essay article answer
      student students
    ].freeze

    def initialize(submission)
      @submission = submission
      @task = submission.writing_task
      @content = submission.content.to_s.strip
    end

    def call
      criteria_scores = {
        "relevance" => relevance_score,
        "instruction_compliance" => instruction_score,
        "clarity_and_organization" => clarity_score,
        "grammar_and_language" => language_score
      }

      score = criteria_scores.sum do |criterion, value|
        weight = CRITERIA_WEIGHTS.fetch(criterion.to_sym)
        value * weight / 100.0
      end.round

      {
        score: score,
        criteria_scores: criteria_scores,
        feedback: feedback_for(criteria_scores),
        recommendation: recommendation_for(score),
        ai_model: "mock-evaluator-v2"
      }
    end

    private

    def keywords_from(text)
      text.to_s.downcase
          .scan(/[a-z]{4,}/)
          .reject { |word| STOP_WORDS.include?(word) }
          .uniq
    end

    def relevance_score
      return 0 if @content.blank?

      assignment_text = [
        @task.title,
        @task.description,
        @task.instructions
      ].compact.join(" ")

      assignment_keywords = keywords_from(assignment_text)
      submission_keywords = keywords_from(@content)

      return 50 if assignment_keywords.empty?

      matching_keywords =
        assignment_keywords & submission_keywords

      coverage = matching_keywords.size.to_f /
                 assignment_keywords.size

      case coverage
      when 0.50..1.0 then 95
      when 0.30...0.50 then 85
      when 0.15...0.30 then 75
      when 0.01...0.15 then 60
      else 35
      end
    end

    def instruction_score
        return 0 if @content.blank?

        word_count = @content.split.size
        word_limit = @task.max_words.presence || 500

        score = word_count <= word_limit ? 85 : 40

        instruction_keywords = keywords_from(@task.instructions)
        submission_keywords = keywords_from(@content)

        unless instruction_keywords.empty?
          matching_keywords =
            instruction_keywords & submission_keywords

          coverage = matching_keywords.size.to_f /
                     instruction_keywords.size

          score += if coverage >= 0.50
                     15
                   elsif coverage >= 0.30
                     10
                   elsif coverage >= 0.15
                     5
                   else
                     -10
                   end
        end

        [[score, 0].max, 100].min
      end
    def clarity_score
      words = @content.split
      return 0 if words.empty?

      sentences = @content.split(/[.!?]+/).reject(&:blank?)
      return 45 if sentences.empty?

      average_sentence_length =
        words.size.to_f / sentences.size

      average_sentence_length.between?(5, 25) ? 85 : 60
    end

    def language_score
      return 0 if @content.blank?

      score = 70

      score -= 15 if @content.match?(/\s{2,}/)
      score -= 15 if @content.match?(/[!?]{3,}/)

      [[score, 0].max, 100].min
    end
    def specific_feedback
        suggestions = []

        word_count = @content.split.size
        word_limit = @task.max_words.presence || 500
        instruction_keywords = keywords_from(@task.instructions)
        submission_keywords = keywords_from(@content)

        missing_keywords = instruction_keywords - submission_keywords

        if missing_keywords.any?
          suggestions << "Potentially unaddressed instruction terms: #{missing_keywords.first(5).join(', ')}. Check that your response addresses these concepts."
        end

        if word_count > word_limit
          suggestions << "Your submission contains #{word_count} words, exceeding the limit of #{word_limit} words."
        end

        if @content.match?(/\s{2,}/)
          suggestions << "Review spacing and remove unnecessary consecutive spaces."
        end

        if @content.match?(/[!?]{3,}/)
          suggestions << "Reduce excessive question marks or exclamation marks."
        end

        sentences = @content.split(/[.!?]+/).reject(&:blank?)

        if sentences.any?
          average_length = @content.split.size.to_f / sentences.size

          if average_length > 25
            suggestions << "Consider breaking long sentences into shorter, clearer sentences."
          elsif average_length < 5
            suggestions << "Consider developing your ideas with more complete sentences."
          end
        end

        suggestions
      end
    def feedback_for(scores)
      strengths = scores.select do |_criterion, value|
        value >= 80
      end.keys

      improvements = scores.select do |_criterion, value|
        value < 80
      end.keys

      feedback = []

      if strengths.any?
        feedback << "Potential strengths: #{strengths.join(', ').tr('_', ' ')}."
      end

      if improvements.any?
        feedback << "Areas to improve: #{improvements.join(', ').tr('_', ' ')}."
      end

      feedback << "Relevance is estimated through keyword matching, not semantic understanding."
      feedback << "This is an automated mock assessment and not a real AI judgment."

      feedback.concat(specific_feedback)
      feedback.join(" ")
    end

    def recommendation_for(score)
        "review"
    end
  end
